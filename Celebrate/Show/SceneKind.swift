/// The seasonal and festive settings the fireworks can be shown over.
enum SceneKind: String, Codable, CaseIterable, Identifiable, Sendable {
    case newYear, winter, spring, summer, autumn, halloween
    case forest, plain, town, farm, snowfield, downtown
    case birthday, anniversary, hanami, wedding
    case valentine, easter, independenceDay, launchPad
    case hauntedForest
    case chineseNewYear, holi, passover, oktoberfest, kwanzaa
    case ghostFestival, obon, boxingDay, winterSolstice, mayDay, stPatricksDay

    var id: Self { self }

    var title: String {
        switch self {
        case .newYear: "New Year's Eve"
        case .winter: "Winter Holidays"
        case .spring: "Spring Blossoms"
        case .summer: "Summer Lanterns"
        case .autumn: "Autumn Harvest"
        case .halloween: "Halloween"
        case .forest: "Forest"
        case .plain: "Open Plain"
        case .town: "Small Town"
        case .farm: "Farm"
        case .snowfield: "Snowy Field"
        case .downtown: "Downtown"
        case .birthday: "Birthday"
        case .anniversary: "Anniversary"
        case .hanami: "Japanese Hanami"
        case .wedding: "Wedding"
        case .valentine: "Valentine's Day"
        case .easter: "Easter"
        case .independenceDay: "Fourth of July"
        case .launchPad: "NASA Launch Pad"
        case .hauntedForest: "Haunted Forest"
        case .chineseNewYear: "Chinese New Year"
        case .holi: "Holi"
        case .passover: "Passover"
        case .oktoberfest: "Oktoberfest"
        case .kwanzaa: "Kwanzaa"
        case .ghostFestival: "Ghost Festival"
        case .obon: "Obon"
        case .boxingDay: "Boxing Day"
        case .winterSolstice: "Winter Solstice"
        case .mayDay: "May Day / Labor Day"
        case .stPatricksDay: "St. Patrick's Day"
        }
    }

    var symbol: String {
        switch self {
        case .newYear: "building.2"
        case .winter: "snowflake"
        case .spring: "camera.macro"
        case .summer: "sun.max"
        case .autumn: "leaf"
        case .halloween: "moon.stars"
        case .forest: "tree"
        case .plain: "mountain.2"
        case .town: "house"
        case .farm: "carrot"
        case .snowfield: "cloud.snow"
        case .downtown: "building.columns"
        case .birthday: "birthday.cake"
        case .anniversary: "heart"
        case .hanami: "lamp.table"
        case .wedding: "bell"
        case .valentine: "heart.circle"
        case .easter: "hare"
        case .independenceDay: "flag"
        case .launchPad: "airplane.departure"
        case .hauntedForest: "eye"
        case .chineseNewYear: "fireworks"
        case .holi: "paintpalette"
        case .passover: "cup.and.saucer"
        case .oktoberfest: "mug"
        case .kwanzaa: "flame"
        case .ghostFestival: "wind"
        case .obon: "figure.dance"
        case .boxingDay: "gift"
        case .winterSolstice: "snowflake.circle"
        case .mayDay: "figure.2.arms.open"
        case .stPatricksDay: "suit.club"
        }
    }
}
