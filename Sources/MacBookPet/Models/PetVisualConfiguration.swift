import Foundation

enum PetVisualState: String, CaseIterable, Codable {
    case normal
    case happy
    case scared
    case sleeping
    case eating
    case hungry

    init(expression: PetExpression) {
        switch expression {
        // Music playback uses the same happy artwork as a click reaction.
        // The listening motion is applied independently by `PetView`.
        case .happy, .listening:
            self = .happy
        case .scared:
            self = .scared
        case .sleeping:
            self = .sleeping
        case .hungry:
            self = .hungry
        default:
            self = .normal
        }
    }
}

enum PetBaseVisualSource: Equatable, Codable {
    case officialSkin
    /// A shipped state image that is rendered as a complete official visual.
    case bundledAsset(name: String)
    case importedAsset(id: String)
}

enum PetActionFrequency: String, CaseIterable, Codable {
    case low
    case medium
    case high
}

enum PetSleepingEffect: String, CaseIterable, Codable {
    case bubbles
    case zzz
}

enum PetEyeModuleKind: String, CaseIterable, Codable {
    case expressionDriven
    /// The white sclera and pupil pair used by the default cat appearance.
    case catDefault
    case tracking
    /// The small block-eye shape, kept identical to `tracking` but rendered black.
    case trackingBlack
    /// A hand-drawn shiba inu eye pair with a dedicated closed-eye blink frame.
    case shibaWatercolor
    /// A small dark chocolate-bean eye extracted from the Little Cookie pet.
    case cookieBlackBean
    case happy
    case scared
    case sleeping
    case eating
    case hungry

    var supportsEyeColorSelection: Bool {
        switch self {
        case .tracking, .happy, .scared, .sleeping:
            true
        default:
            false
        }
    }
}

enum PetEyeColorMode: String, CaseIterable, Codable {
    case automatic
    case black
    case white
    case brown
}

struct NormalizedVisualPoint: Equatable, Codable {
    var x: Double
    var y: Double

    static let center = NormalizedVisualPoint(x: 0.5, y: 0.5)
}

struct NormalizedVisualOffset: Equatable, Codable {
    var x: Double
    var y: Double

    static let zero = NormalizedVisualOffset(x: 0, y: 0)
}

struct PetEyeModuleConfiguration: Equatable, Codable {
    var kind: PetEyeModuleKind
    var center: NormalizedVisualPoint
    var scale: Double
    var spacing: Double
    var rightEyeOffsetY: Double?
    var leftEyeOffset: NormalizedVisualOffset?
    var rightEyeOffset: NormalizedVisualOffset?
    var colorMode: PetEyeColorMode?
    var outerEyeScale: Double?
    var pupilScale: Double?
    /// The horizontal separation added between the two pupils, without moving the eye whites.
    var pupilSpacing: Double?
    /// A per-state multiplier for how far the pupils follow the pointer.
    var pupilGazeScale: Double?
    /// A user-imported eye image, rendered as a pair instead of an official eye style.
    var customAssetID: String?

    init(
        kind: PetEyeModuleKind,
        center: NormalizedVisualPoint = .center,
        scale: Double = 1,
        spacing: Double = 11,
        rightEyeOffsetY: Double? = nil,
        leftEyeOffset: NormalizedVisualOffset? = nil,
        rightEyeOffset: NormalizedVisualOffset? = nil,
        colorMode: PetEyeColorMode? = nil,
        outerEyeScale: Double? = nil,
        pupilScale: Double? = nil,
        pupilSpacing: Double? = nil,
        pupilGazeScale: Double? = nil,
        customAssetID: String? = nil
    ) {
        self.kind = kind
        self.center = center
        self.scale = scale
        self.spacing = spacing
        self.rightEyeOffsetY = rightEyeOffsetY
        self.leftEyeOffset = leftEyeOffset
        self.rightEyeOffset = rightEyeOffset
        self.colorMode = colorMode
        self.outerEyeScale = outerEyeScale
        self.pupilScale = pupilScale
        self.pupilSpacing = pupilSpacing
        self.pupilGazeScale = pupilGazeScale
        self.customAssetID = customAssetID
    }

    var resolvedColorMode: PetEyeColorMode {
        colorMode ?? .automatic
    }

    /// Resolves the selected color for the editor. Legacy layouts use
    /// `automatic`, whose visible default is supplied by the current pet skin.
    func colorSelectionMode(
        automaticColor: PetEyeColorMode
    ) -> PetEyeColorMode {
        switch resolvedColorMode {
        case .automatic:
            automaticColor
        case .black:
            .black
        case .white:
            .white
        case .brown:
            .brown
        }
    }

    var resolvedOuterEyeScale: Double {
        outerEyeScale ?? 1
    }

    var resolvedPupilScale: Double {
        pupilScale ?? 1
    }

    var resolvedPupilSpacing: Double {
        pupilSpacing ?? 0
    }

    var resolvedPupilGazeScale: Double {
        pupilGazeScale ?? 1
    }

    var areEyesAligned: Bool {
        leftEyeOffset == nil && rightEyeOffset == nil
    }

    mutating func setEyesAligned(_ isAligned: Bool) {
        if isAligned {
            leftEyeOffset = nil
            rightEyeOffset = nil
        } else {
            leftEyeOffset = leftEyeOffset ?? .zero
            rightEyeOffset = rightEyeOffset ?? .zero
        }
    }

    func eyeStyles(for expression: PetExpression) -> (left: EyeStyle, right: EyeStyle) {
        switch kind {
        case .expressionDriven:
            return (expression.leftEye, expression.rightEye)
        case .catDefault:
            return (.round, .round)
        case .tracking:
            return (.round, .round)
        case .trackingBlack:
            return (.round, .round)
        case .shibaWatercolor:
            return (.round, .round)
        case .cookieBlackBean:
            return (.round, .round)
        case .happy:
            return (.smile, .smile)
        case .scared:
            return (.chevronRight, .chevronLeft)
        case .sleeping:
            return (.invertedSmile, .invertedSmile)
        case .eating:
            return (.sleepy, .sleepy)
        case .hungry:
            return (.annoyedRight, .annoyedLeft)
        }
    }

    func followsMouse(for expression: PetExpression) -> Bool {
        switch kind {
        case .expressionDriven:
            return expression.allowsMouseGaze
        case .catDefault:
            return true
        case .tracking:
            return true
        case .trackingBlack:
            return true
        case .shibaWatercolor:
            return false
        case .happy, .scared, .sleeping, .eating, .hungry:
            return false
        case .cookieBlackBean:
            return true
        }
    }

    var allowsBlinking: Bool {
        switch kind {
        case .expressionDriven, .catDefault, .tracking, .trackingBlack, .shibaWatercolor, .cookieBlackBean:
            return true
        case .happy, .scared, .sleeping, .eating, .hungry:
            return false
        }
    }

    /// This official type must remain black even if an older saved color setting exists.
    var usesFixedBlackColor: Bool {
        kind == .trackingBlack
    }

    /// These eye styles are a single visible layer rather than a white sclera
    /// with a separate pupil, so they share the compact single-color controls.
    var usesSingleColorEyeControls: Bool {
        switch kind {
        case .tracking, .trackingBlack, .cookieBlackBean, .happy, .scared, .sleeping:
            true
        default:
            false
        }
    }

    var supportsEyeColorSelection: Bool {
        kind.supportsEyeColorSelection
    }
}

struct PetStateVisualConfiguration: Equatable, Codable {
    var base: PetBaseVisualSource
    var eyes: PetEyeModuleConfiguration?
    var baseOffset: NormalizedVisualOffset? = nil
    /// A runtime display multiplier. It is saved with the layout but never
    /// changes the imported image file itself.
    var baseScale: Double? = nil
    /// `nil` preserves the normal speed.  Kept on the state so each pet mood can
    /// use a different animation tempo without changing the imported asset.
    var animationPlaybackRate: Double? = nil
    /// Optional short animation associated with this state. It is kept separate
    /// from the default visual so the editor can preview it independently.
    var actionAssetID: String? = nil
    var actionAnimationPlaybackRate: Double? = nil
    /// Replaces the legacy single action slot when the user adds more than one.
    var actionAssetIDs: [String]? = nil
    var actionFrequency: PetActionFrequency? = nil
    /// `nil` keeps the default breathing effect enabled for compatibility with
    /// existing custom pets that were saved before this setting was introduced.
    var sleepingBreathEnabled: Bool? = nil
    /// `nil` keeps the original bubble effect for custom pets saved before the
    /// sleep-effect selector was introduced.
    var sleepingEffect: PetSleepingEffect? = nil

    var resolvedActionAssetIDs: [String] {
        actionAssetIDs ?? actionAssetID.map { [$0] } ?? []
    }

    var resolvedActionFrequency: PetActionFrequency {
        actionFrequency ?? .medium
    }

    var resolvedSleepingBreathEnabled: Bool {
        sleepingBreathEnabled ?? true
    }

    var resolvedSleepingEffect: PetSleepingEffect {
        sleepingEffect ?? .bubbles
    }

    var resolvedBaseScale: Double {
        min(max(baseScale ?? 1, 0.5), 2)
    }

    mutating func appendActionAsset(_ assetID: String) {
        var assetIDs = resolvedActionAssetIDs
        assetIDs.append(assetID)
        actionAssetIDs = assetIDs
        actionAssetID = nil
    }
}

struct PetVisualConfiguration: Equatable, Codable {
    private var states: [PetVisualState: PetStateVisualConfiguration]
    private var bottomPetEnabled: Bool?
    /// `nil` preserves the standard music-swaying behavior for existing pets.
    private var musicSwayingEnabled: Bool?
    /// `nil` preserves normal gravity for configurations saved before this
    /// preference was introduced.
    private var gravityEnabled: Bool?

    init(
        states: [PetVisualState: PetStateVisualConfiguration],
        bottomPetEnabled: Bool? = nil,
        musicSwayingEnabled: Bool? = nil,
        gravityEnabled: Bool? = nil
    ) {
        self.states = states
        self.bottomPetEnabled = bottomPetEnabled
        self.musicSwayingEnabled = musicSwayingEnabled
        self.gravityEnabled = gravityEnabled
    }

    func configuration(for state: PetVisualState) -> PetStateVisualConfiguration {
        states[state] ?? states[.normal] ?? Self.fallbackState
    }

    var referencedAssetIDs: Set<String> {
        states.values.reduce(into: Set<String>()) { assetIDs, state in
            if case let .importedAsset(id) = state.base {
                assetIDs.insert(id)
            }
            if let actionAssetID = state.actionAssetID {
                assetIDs.insert(actionAssetID)
            }
            assetIDs.formUnion(state.actionAssetIDs ?? [])
            if let customEyeAssetID = state.eyes?.customAssetID {
                assetIDs.insert(customEyeAssetID)
            }
        }
    }

    var resolvedBottomPetEnabled: Bool {
        bottomPetEnabled ?? false
    }

    var resolvedGravityEnabled: Bool {
        gravityEnabled ?? true
    }

    var resolvedMusicSwayingEnabled: Bool {
        musicSwayingEnabled ?? true
    }

    mutating func setBottomPetEnabled(_ isEnabled: Bool) {
        bottomPetEnabled = isEnabled
    }

    mutating func setGravityEnabled(_ isEnabled: Bool) {
        gravityEnabled = isEnabled
    }

    mutating func setMusicSwayingEnabled(_ isEnabled: Bool) {
        musicSwayingEnabled = isEnabled
    }

    mutating func restoreMusicSwayingEnabled(from official: PetVisualConfiguration) {
        musicSwayingEnabled = official.musicSwayingEnabled
    }

    mutating func setConfiguration(
        _ configuration: PetStateVisualConfiguration,
        for state: PetVisualState
    ) {
        states[state] = configuration
    }

    mutating func removeConfiguration(for state: PetVisualState) {
        guard state != .normal else { return }
        states.removeValue(forKey: state)
    }

    func fillingMissingStates(from defaults: PetVisualConfiguration) -> PetVisualConfiguration {
        var result = self
        if result.bottomPetEnabled == nil {
            result.bottomPetEnabled = defaults.bottomPetEnabled
        }
        if result.musicSwayingEnabled == nil {
            result.musicSwayingEnabled = defaults.musicSwayingEnabled
        }
        if result.gravityEnabled == nil {
            result.gravityEnabled = defaults.gravityEnabled
        }
        for state in PetVisualState.allCases where result.states[state] == nil {
            result.states[state] = defaults.configuration(for: state)
        }
        return result
    }

    /// Removes controls that had no effect on the single-layer black-bean eye.
    /// The old movement value was never rendered, so start it at the previous
    /// full-follow behavior rather than preserving an arbitrary slider value.
    mutating func resetLegacyCookieBlackBeanEyeControls() -> Bool {
        var didReset = false

        for state in PetVisualState.allCases {
            guard var stateConfiguration = states[state],
                  var eyes = stateConfiguration.eyes,
                  eyes.kind == .cookieBlackBean
            else { continue }

            eyes.outerEyeScale = nil
            eyes.pupilSpacing = nil
            eyes.pupilGazeScale = 1
            stateConfiguration.eyes = eyes
            states[state] = stateConfiguration
            didReset = true
        }

        return didReset
    }

    mutating func replaceLegacyTrackingBlackEyes() -> Bool {
        var didReplace = false

        for state in PetVisualState.allCases {
            guard var stateConfiguration = states[state],
                  var eyes = stateConfiguration.eyes,
                  eyes.kind == .trackingBlack
            else { continue }

            eyes.kind = .tracking
            eyes.colorMode = .black
            stateConfiguration.eyes = eyes
            states[state] = stateConfiguration
            didReplace = true
        }

        return didReplace
    }

    private static let fallbackState = PetStateVisualConfiguration(
        base: .officialSkin,
        eyes: nil
    )
}

enum PetVisualDefaults {
    static func configuration(petID: String, skinID: String) -> PetVisualConfiguration {
        switch petID {
        case PetCatalog.frog.id:
            return frog
        case PetCatalog.cat.id:
            return cat(skinID: skinID)
        case PetCatalog.dog.id:
            return dog(skinID: skinID)
        case PetCatalog.cookie.id:
            return cookie
        case PetCatalog.pig.id:
            return pig
        default:
            return cube
        }
    }

    static let cube = PetVisualConfiguration(
        states: [
            .normal: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(kind: .expressionDriven)
            ),
            .happy: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(kind: .happy)
            ),
            .scared: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(kind: .scared)
            ),
            .sleeping: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(kind: .sleeping)
            ),
            .eating: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(kind: .eating)
            ),
            .hungry: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(kind: .hungry)
            )
        ]
    )

    static let frog = configuration(
        eyeLayout: PetEyeModuleConfiguration(
            kind: .expressionDriven,
            center: NormalizedVisualPoint(x: 33.5 / 66, y: 19.3 / 66),
            spacing: 4.2,
            rightEyeOffsetY: 0.5
        )
    )

    static let pig = PetVisualConfiguration(
        states: [
            .normal: PetStateVisualConfiguration(
                base: .bundledAsset(name: "PigPet"),
                eyes: PetEyeModuleConfiguration(
                    kind: .catDefault,
                    center: NormalizedVisualPoint(x: 0.48824542297979795, y: 0.3055871212121212),
                    scale: 0.9792114825581395,
                    spacing: -0.12293198529411775,
                    colorMode: .brown,
                    outerEyeScale: 0.770286075367647,
                    pupilScale: 0.7664929917279413,
                    pupilSpacing: -0.5948988970588234,
                    pupilGazeScale: 0.3
                ),
                baseOffset: .zero
            ),
            .happy: pigExpressionState(.happy, scale: 0.5757321947674419),
            .scared: pigExpressionState(.scared, scale: 0.5346257267441861),
            .sleeping: pigExpressionState(
                .sleeping,
                scale: 0.5590170784883721,
                center: NormalizedVisualPoint(x: 0.49152035984848486, y: 0.30586332070707073)
            ),
            .eating: pigExpressionState(
                .eating,
                scale: 0.56,
                base: .bundledAsset(name: "PigPetEating")
            ),
            .hungry: pigExpressionState(.hungry, scale: 0.5)
        ]
    )

    // The editor previously saved this default along with changes to other states.
    static let legacyPigEatingState = pigExpressionState(.eating, scale: 0.77)

    private static func pigExpressionState(
        _ kind: PetEyeModuleKind,
        scale: Double,
        center: NormalizedVisualPoint = NormalizedVisualPoint(x: 0.493, y: 0.325),
        base: PetBaseVisualSource = .bundledAsset(name: "PigPet")
    ) -> PetStateVisualConfiguration {
        PetStateVisualConfiguration(
            base: base,
            eyes: PetEyeModuleConfiguration(
                kind: kind,
                center: center,
                scale: scale,
                spacing: 10,
                colorMode: .brown,
                outerEyeScale: 0.83,
                pupilScale: 0.92,
                pupilGazeScale: 0.3
            )
        )
    }

    static let cookie = PetVisualConfiguration(
        states: [
            .normal: cookieNormalState,
            .happy: cookieFaceState(
                eyes: PetEyeModuleConfiguration(
                    kind: .happy,
                    center: NormalizedVisualPoint(x: 0.5058791035353535, y: 0.41216303661616166),
                    scale: 0.6333666424418604,
                    spacing: 11.96278782894737,
                    rightEyeOffsetY: -0.6,
                    colorMode: .brown,
                    pupilScale: 0.5,
                    pupilGazeScale: 0.27377158717105265
                )
            ),
            .scared: cookieFaceState(
                eyes: PetEyeModuleConfiguration(
                    kind: .scared,
                    center: NormalizedVisualPoint(x: 0.5058791035353535, y: 0.41216303661616166),
                    scale: 0.6333666424418604,
                    spacing: 12.879607681888547,
                    rightEyeOffsetY: -0.6,
                    colorMode: .brown,
                    pupilScale: 0.5,
                    pupilGazeScale: 0.27377158717105265
                )
            ),
            .sleeping: PetStateVisualConfiguration(
                base: .bundledAsset(name: "CookiePetFaceless"),
                eyes: PetEyeModuleConfiguration(
                    kind: .sleeping,
                    center: NormalizedVisualPoint(x: 0.5098248106060606, y: 0.3701270517676768),
                    scale: 0.6694222383720931,
                    spacing: 8.169117647058826,
                    colorMode: .brown
                ),
                sleepingEffect: .bubbles
            ),
            .eating: cookieFaceState(
                eyes: PetEyeModuleConfiguration(
                    kind: .happy,
                    center: NormalizedVisualPoint(x: 0.5058791035353535, y: 0.41216303661616166),
                    scale: 0.6333666424418604,
                    spacing: 12.879607681888547,
                    rightEyeOffsetY: -0.6,
                    colorMode: .brown,
                    pupilScale: 0.5,
                    pupilGazeScale: 0.27377158717105265
                )
            ),
            .hungry: cookieFaceState(
                eyes: PetEyeModuleConfiguration(
                    kind: .happy,
                    center: NormalizedVisualPoint(x: 0.5058791035353535, y: 0.41216303661616166),
                    scale: 0.6333666424418604,
                    spacing: 12.879607681888547,
                    rightEyeOffsetY: -0.6,
                    colorMode: .brown,
                    pupilScale: 0.5,
                    pupilGazeScale: 0.27377158717105265
                )
            )
        ]
    )

    private static let cookieNormalState = PetStateVisualConfiguration(
        base: .bundledAsset(name: "CookiePetFaceless"),
        eyes: PetEyeModuleConfiguration(
            kind: .cookieBlackBean,
            center: NormalizedVisualPoint(x: 0.5, y: 0.44),
            scale: 1.2,
            spacing: -1.22080592105263,
            rightEyeOffsetY: -0.6,
            pupilScale: 0.5,
            pupilGazeScale: 0.27377158717105265
        )
    )

    private static func cookieFaceState(
        eyes: PetEyeModuleConfiguration
    ) -> PetStateVisualConfiguration {
        PetStateVisualConfiguration(
            base: .bundledAsset(name: "CookiePetFaceless"),
            eyes: eyes
        )
    }

    static let shiba = PetVisualConfiguration(
        states: [
            .normal: PetStateVisualConfiguration(
                base: .bundledAsset(name: "ShibaPet"),
                eyes: PetEyeModuleConfiguration(
                    kind: .shibaWatercolor,
                    center: NormalizedVisualPoint(x: 0.4963699494949495, y: 0.3116911300505051),
                    scale: 0.5,
                    spacing: 3.676809210526315,
                    pupilScale: 0.5482884457236842
                ),
                baseOffset: NormalizedVisualOffset(x: 0.0012866436100131755, y: 0.015014273166447073),
                baseScale: 1.15
            ),
            .happy: PetStateVisualConfiguration(
                base: .bundledAsset(name: "ShibaPetHappy"), eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.015151515151515152), baseScale: 1.15
            ),
            .scared: PetStateVisualConfiguration(
                base: .bundledAsset(name: "ShibaPetScaredApproved"), eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.030303030303030304), baseScale: 1.15
            ),
            .sleeping: PetStateVisualConfiguration(
                base: .bundledAsset(name: "ShibaPetSleeping"), eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.1515151515151515), baseScale: 1.15
            ),
            .eating: PetStateVisualConfiguration(
                base: .bundledAsset(name: "ShibaPetEating"), eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.015151515151515152), baseScale: 1.15
            ),
            .hungry: PetStateVisualConfiguration(
                base: .bundledAsset(name: "ShibaPetHungry"), eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.06060606060606061), baseScale: 1.1
            )
        ]
    )

    static func dog(skinID: String) -> PetVisualConfiguration {
        skinID == "dog.beagle" ? beagle : shiba
    }

    // Promoted from the approved "垂耳小猎犬" custom pet. Every state is
    // shipped in the app bundle so this skin remains available without the
    // original user's Application Support customization files.
    static let beagle = PetVisualConfiguration(
        states: [
            .normal: PetStateVisualConfiguration(
                base: .bundledAsset(name: "BeaglePetNormal"),
                eyes: PetEyeModuleConfiguration(
                    kind: .catDefault,
                    center: NormalizedVisualPoint(
                        x: 0.47362294823232326,
                        y: 0.3209635416666667
                    ),
                    scale: 0.9880995639534884,
                    spacing: -0.42475328947368496,
                    outerEyeScale: 0.9554764597039475,
                    pupilScale: 0.670178865131579,
                    pupilSpacing: -1.263928865131579,
                    pupilGazeScale: 0.30499588815789475
                )
            ),
            .happy: PetStateVisualConfiguration(
                base: .bundledAsset(name: "BeaglePetHappy"),
                eyes: nil
            ),
            .scared: PetStateVisualConfiguration(
                base: .bundledAsset(name: "BeaglePetScared"),
                eyes: nil,
                baseScale: 1.05
            ),
            .sleeping: PetStateVisualConfiguration(
                base: .bundledAsset(name: "BeaglePetSleeping"),
                eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.1515151515151515),
                sleepingEffect: .bubbles
            ),
            .eating: PetStateVisualConfiguration(
                base: .bundledAsset(name: "BeaglePetEating"),
                eyes: nil
            ),
            .hungry: PetStateVisualConfiguration(
                base: .bundledAsset(name: "BeaglePetHungry"),
                eyes: nil
            )
        ]
    )

    static func cat(skinID: String) -> PetVisualConfiguration {
        switch skinID {
        case "cat.classic":
            return orangeTabby
        case "cat.grayTabby":
            return grayTabby
        case "cat.calico":
            return calico
        case "cat.black":
            return black
        case "cat.siamese":
            return siamese
        case "cat.yellow":
            return yellow
        default:
            return configuration(eyeLayout: catEyeLayout(skinID: skinID))
        }
    }

    // Promoted from the visual editor so first-time users see the approved
    // orange tabby layout for every state without needing a local override.
    private static let orangeTabby = PetVisualConfiguration(
        states: [
            .normal: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .expressionDriven,
                    center: NormalizedVisualPoint(
                        x: 0.49242424242424243,
                        y: 0.3181818181818182
                    ),
                    scale: 1,
                    spacing: -1.2937959558823522,
                    outerEyeScale: 1.2254566865808822,
                    pupilScale: 0.8321030560661764
                )
            ),
            .happy: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .happy,
                    center: NormalizedVisualPoint(
                        x: 0.4916942866161616,
                        y: 0.32733585858585856
                    ),
                    scale: 1,
                    spacing: -0.8687040441176457
                )
            ),
            .scared: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .scared,
                    center: NormalizedVisualPoint(
                        x: 0.49242424242424243,
                        y: 0.3181818181818182
                    ),
                    scale: 0.841021369485294,
                    spacing: -0.8755974264705877,
                    colorMode: .black
                )
            ),
            .sleeping: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.14393939393939387)
            ),
            .eating: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil
            ),
            .hungry: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil
            )
        ]
    )

    // Promoted from the approved in-app layout so new users receive the
    // complete greedy-cat expression set without a saved local override.
    private static let grayTabby = PetVisualConfiguration(
        states: [
            .normal: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .expressionDriven,
                    center: NormalizedVisualPoint(
                        x: 0.46894728535353536,
                        y: 0.19986979166666666
                    ),
                    scale: 1,
                    spacing: -1.972794117647057,
                    pupilScale: 0.677734375
                )
            ),
            .happy: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .happy,
                    center: NormalizedVisualPoint(
                        x: 0.4727272727272727,
                        y: 0.2393939393939394
                    ),
                    scale: 1,
                    spacing: -2.8
                )
            ),
            .scared: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .scared,
                    center: NormalizedVisualPoint(
                        x: 0.46888809974747475,
                        y: 0.22492503156565657
                    ),
                    scale: 0.7711827895220588,
                    spacing: 0.3169577205882348
                )
            ),
            .sleeping: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.06060606060606061)
            ),
            .eating: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil
            ),
            .hungry: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil
            )
        ]
    )

    // Promoted from the current approved editor layout so new users receive
    // the complete calico expression set without a saved local override.
    private static let calico = PetVisualConfiguration(
        states: [
            .normal: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .expressionDriven,
                    center: NormalizedVisualPoint(x: 0.4424715909090909, y: 0.27434501262626265),
                    spacing: -2.8,
                    pupilScale: 0.6925551470588235
                )
            ),
            .happy: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .happy,
                    center: NormalizedVisualPoint(x: 0.44566761363636365, y: 0.28963462752525254),
                    spacing: -2.8
                )
            ),
            .scared: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .scared,
                    center: NormalizedVisualPoint(x: 0.4424715909090909, y: 0.2913510101010101),
                    scale: 0.7367589613970588,
                    spacing: 1.388878676470588
                )
            ),
            .sleeping: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.14393939393939387)
            ),
            .eating: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .eating,
                    center: NormalizedVisualPoint(x: 0.4514875315656566, y: 0.3271977588383838),
                    spacing: -2.8,
                    outerEyeScale: 0.917580997242647,
                    pupilScale: 0.641802619485294
                )
            ),
            .hungry: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil
            )
        ]
    )

    // Promoted from the current approved editor layout so new users receive
    // the complete black-cat expression set without a saved local override.
    private static let black = PetVisualConfiguration(
        states: [
            .normal: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .expressionDriven,
                    center: NormalizedVisualPoint(x: 0.46705334595959597, y: 0.2916074810606061),
                    spacing: -2.8
                )
            ),
            .happy: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .happy,
                    center: NormalizedVisualPoint(x: 0.4644689078282828, y: 0.30567392676767674),
                    scale: 0.8814338235294117,
                    spacing: -1.2708180147058812
                )
            ),
            .scared: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .scared,
                    center: NormalizedVisualPoint(x: 0.46519886363636365, y: 0.3057528409090909),
                    scale: 0.6742446001838235,
                    spacing: 0.5226102941176496
                )
            ),
            .sleeping: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.20454545454545442)
            ),
            .eating: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil
            ),
            .hungry: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil
            )
        ]
    )

    // Promoted from the visual editor so first-time users see the approved
    // eye placement for every Siamese state without needing a local override.
    private static let siamese = PetVisualConfiguration(
        states: [
            .normal: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .expressionDriven,
                    center: NormalizedVisualPoint(
                        x: 0.43367266414141414,
                        y: 0.3266256313131313
                    ),
                    spacing: -2.8
                )
            ),
            .happy: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .happy,
                    center: NormalizedVisualPoint(
                        x: 0.43211410984848486,
                        y: 0.35108901515151514
                    ),
                    spacing: -2.8
                )
            ),
            .scared: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: PetEyeModuleConfiguration(
                    kind: .scared,
                    center: NormalizedVisualPoint(
                        x: 0.4321338383838384,
                        y: 0.3512863005050505
                    ),
                    scale: 0.743798828125,
                    spacing: -0.1447265625000007
                )
            ),
            .sleeping: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.16666666666666657)
            ),
            .eating: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil
            ),
            .hungry: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil
            )
        ]
    )

    // Yellow Xiaohuang uses complete, state-specific artwork. The offsets and
    // scale are promoted from its approved in-app layout so it is aligned from
    // the first launch without a local customization file.
    private static let yellow = PetVisualConfiguration(
        states: [
            .normal: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.1515151515151515),
                baseScale: 1.1
            ),
            .happy: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil,
                baseOffset: NormalizedVisualOffset(
                    x: 0.015151515151515152,
                    y: 0.16666666666666663
                ),
                baseScale: 1.1
            ),
            .scared: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.1515151515151515),
                baseScale: 1.1
            ),
            .sleeping: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.159090909090909),
                baseScale: 1.1
            ),
            .eating: PetStateVisualConfiguration(
                base: .bundledAsset(name: "CatPetYellowEatingOfficial689cdacb"),
                eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.16666666666666663),
                baseScale: 1.1
            ),
            .hungry: PetStateVisualConfiguration(
                base: .officialSkin,
                eyes: nil,
                baseOffset: NormalizedVisualOffset(x: 0, y: 0.1515151515151515),
                baseScale: 1.1
            )
        ],
        bottomPetEnabled: true,
        musicSwayingEnabled: false
    )

    private static func configuration(
        eyeLayout: PetEyeModuleConfiguration
    ) -> PetVisualConfiguration {
        var happyEyes = eyeLayout
        happyEyes.kind = .happy

        var scaredEyes = eyeLayout
        scaredEyes.kind = .scared

        var sleepingEyes = eyeLayout
        sleepingEyes.kind = .sleeping

        var eatingEyes = eyeLayout
        eatingEyes.kind = .eating

        var hungryEyes = eyeLayout
        hungryEyes.kind = .hungry

        return PetVisualConfiguration(
            states: [
                .normal: PetStateVisualConfiguration(
                    base: .officialSkin,
                    eyes: eyeLayout
                ),
                .happy: PetStateVisualConfiguration(
                    base: .officialSkin,
                    eyes: happyEyes
                ),
                .scared: PetStateVisualConfiguration(
                    base: .officialSkin,
                    eyes: scaredEyes
                ),
                .sleeping: PetStateVisualConfiguration(
                    base: .officialSkin,
                    eyes: sleepingEyes
                ),
                .eating: PetStateVisualConfiguration(
                    base: .officialSkin,
                    eyes: eatingEyes
                ),
                .hungry: PetStateVisualConfiguration(
                    base: .officialSkin,
                    eyes: hungryEyes
                )
            ]
        )
    }

    private static func catEyeLayout(skinID: String) -> PetEyeModuleConfiguration {
        let offsets: (x: Double, y: Double) = switch skinID {
        case "cat.grayTabby": (-1.3, -17.2)
        case "cat.calico": (-3.8, -14.0)
        case "cat.black": (-1.5, -13.5)
        default: (0, -12.0)
        }

        return PetEyeModuleConfiguration(
            kind: .expressionDriven,
            center: NormalizedVisualPoint(
                x: (32.5 + offsets.x) / 66,
                y: (33 + offsets.y) / 66
            ),
            spacing: -2.8
        )
    }
}
