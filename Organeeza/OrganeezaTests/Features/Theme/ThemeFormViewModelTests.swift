import Foundation
import SwiftData
import Testing
@testable import Organeeza

@MainActor
struct ThemeFormViewModelTests {
    let container: ModelContainer
    let repository: ThemeRepository

    init() throws {
        let configuration = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: Theme.self, Exam.self, configurations: configuration)
        self.container = container
        repository = ThemeRepository(context: ModelContext(container))
    }

    @Test func invalidTitleLeavesStoreEmpty() throws {
        let form = ThemeFormViewModel(repository: repository)
        form.title = "   "
        form.colorKey = "red"
        #expect(throws: ThemeError.invalidTitle) { try form.save() }
        let reader = ModelContext(container)
        let saved = try reader.fetch(FetchDescriptor<Theme>())
        #expect(saved.isEmpty)
    }

    @Test func incompleteExamPreventsSaving() throws {
        let form = ThemeFormViewModel(repository: repository)
        form.title = "Física"
        form.colorKey = "red"
        form.setIncludesExams(true)

        #expect(form.examsList.count == 1)
        #expect(!form.canSave)
        #expect(throws: ThemeFormError.missingExamTitle) { try form.save() }
        let themes = try repository.fetchAll()
        #expect(themes.isEmpty)
    }

    @Test func toggleRetainsDraftAndOnlySavesEnabledExams() throws {
        let form = ThemeFormViewModel(repository: repository)
        
        form.title = "  Estudar Física  "
        form.colorKey = "red"
        form.setIncludesExams(true)
        
        try #require(form.examsList.count == 1)
        form.examsList[0].title = " P1 "
        form.setIncludesExams(false)
        form.setIncludesExams(true)
        
        #expect(form.examsList.map(\.title) == [" P1 "])
        #expect(form.canSave)
        
        try form.save()

        let savedThemes = try repository.fetchAll()
        let saved = try #require(savedThemes.first)
        
        #expect(saved.title == "Estudar Física")
        #expect(saved.exams.map(\.title) == ["P1"])

        form.setIncludesExams(false)
        
        try form.save()
        
        let reader = ModelContext(container)
        let themes = try reader.fetch(FetchDescriptor<Theme>())
        let exams = try reader.fetch(FetchDescriptor<Exam>())
        
        #expect(themes.count == 1)
        #expect(themes.first?.exams.isEmpty == true)
        #expect(exams.isEmpty)
    }

    @Test func editsStayInDraftUntilSaved() throws {
        let firstExam = Exam(title: "P1", date: .now)
        let theme = try Theme(title: "Física", helpLevel: 3, colorKey: "red", exams: [firstExam])
        try repository.add(theme)
        let firstID = firstExam.persistentModelID
        let form = ThemeFormViewModel(repository: repository, theme: theme)

        try #require(form.examsList.count == 1)
        form.examsList[0].title = "Recuperação"
        form.title = "Física II"
        #expect(firstExam.title == "P1")
        #expect(theme.title == "Física")

        form.addExam()
        try #require(form.examsList.count == 2)
        form.examsList[1].title = "P2"
        try form.save()
        let reader = ModelContext(container)
        let themes = try reader.fetch(FetchDescriptor<Theme>())
        #expect(themes.count == 1)
        let edited = try #require(themes.first)
        #expect(edited.title == "Física II")
        #expect(Set(edited.exams.map(\.title)) == ["Recuperação", "P2"])
        #expect(edited.exams.first { $0.persistentModelID == firstID }?.title == "Recuperação")
    }
}
