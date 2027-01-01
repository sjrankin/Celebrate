/// Like scenes, gathered for choosing among them.
enum SceneGroup: CaseIterable, Identifiable, Sendable {
    case celebrations, holidays, festivals, seasons, outdoors, places

    var id: Self { self }

    var title: String {
        switch self {
        case .celebrations: "Celebrations"
        case .holidays: "Holidays"
        case .festivals: "Festivals"
        case .seasons: "Seasons"
        case .outdoors: "Great Outdoors"
        case .places: "Towns and Places"
        }
    }

    var symbol: String {
        switch self {
        case .celebrations: "party.popper"
        case .holidays: "gift"
        case .festivals: "sparkles"
        case .seasons: "calendar"
        case .outdoors: "tree"
        case .places: "building.2"
        }
    }

    /// Its scenes, in the order listed; holidays go round the year.
    var scenes: [SceneKind] {
        switch self {
        case .celebrations: [.birthday, .anniversary, .wedding]
        case .holidays:
            [.newYear, .chineseNewYear, .valentine, .stPatricksDay, .passover, .easter,
             .mayDay, .independenceDay, .halloween, .winter, .boxingDay, .kwanzaa]
        case .festivals: [.holi, .hanami, .ghostFestival, .obon, .oktoberfest]
        case .seasons: [.spring, .summer, .autumn, .winterSolstice]
        case .outdoors: [.forest, .hauntedForest, .plain, .farm, .snowfield]
        case .places: [.town, .downtown, .launchPad]
        }
    }
}
