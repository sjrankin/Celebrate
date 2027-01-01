import Foundation
import Testing
@testable import Celebrate

@MainActor
struct MovieSavingTests {
    private let movie = URL.temporaryDirectory.appending(path: "Saving.mp4")

    @Test func goesToPhotosWithoutAskingWhere() async {
        let model = StageModel()
        model.saveToPhotos = { _ in }
        await model.offer(movie)
        #expect(model.isShowingSavedNotice)
        #expect(!model.isMovingMovie)
    }

    @Test func staysAvailableWhenPhotosRefuses() async {
        let model = StageModel()
        model.saveToPhotos = { _ in throw VideoError.photosNotAllowed }
        await model.offer(movie)
        #expect(!model.isShowingSavedNotice)
        #expect(model.photoLibraryProblem != nil)
        #expect(model.finishedMovie == movie)
    }

    @Test func asksWhereWithoutAPhotoLibrary() async {
        let model = StageModel()
        model.saveToPhotos = nil
        await model.offer(movie)
        #expect(model.isMovingMovie)
    }
}
