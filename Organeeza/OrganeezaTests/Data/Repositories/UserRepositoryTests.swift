//
//  UserRepositoryTests.swift
//  Organeeza
//
//  Created by Pedro Canute on 30/11/26.
//

import Testing
import SwiftData
import Foundation

@testable import Organeeza

struct UserRepositoryTests {
    private let container: ModelContainer
    private let repository: UserRepository
    
    init() throws {
        let schema = Schema(User.self, Theme.self, Exam.self)
        let config = ModelConfiguration(isStoredInMemoryOnly: true)
        let container = try ModelContainer(for: schema, configurations: [config])
        self.container = container
        let context = ModelContext(container)
        self.repository = UserRepository(context: context)
        self.user = try User(name: "canuteco", studyDayCount: 5, availableMinutesPerDay: 140)
        context.insert(user)
        try context.save()
    }
    
    var user: User
    
    
    @Test func fetchProfile() throws {
        let result = try repository.fetchProfile()
        let profile = try #require(result)
        #expect(profile.persistentModelID == user.persistentModelID)
    }
    
    //Teste de regra de negócio: o app permite apenas 1 usuário
    @Test(arguments: [("canuteco", 2, arguments: 220)]) func rejectUserCreation(name: String, studyDayCount: Int, availableMinutesPerDay: Int) throws {
        #expect(throws: UserRepositoryError.userAlreadyExists){
            try repository.create(name: name, studyDayCount: studyDayCount, availableMinutesPerDay: availableMinutesPerDay)
        }
    }
    
    @Test(arguments: [("Pedro Canute", 2, 1339)]) func updateUser(name: String, studyDayCount: Int, availableMinutesPerDay: Int) throws {
        try repository.update(user: self.user, name: name, studyDayCount: studyDayCount, availableMinutesPerDay: availableMinutesPerDay, avatar: .lightGreen)
        #expect(self.user.name == "Pedro Canute")
        #expect(self.user.studyDayCount == 2)
        #expect(self.user.availableMinutesPerDay == 1339)
        
        //Faz uma busca para verificar se o update realmente salvou as alterações
        let reader = UserRepository(context: ModelContext(container))
        let result = try reader.fetchProfile()
        let savedUser = try #require(result)
        
        #expect(savedUser.name == name)
        #expect(savedUser.studyDayCount == studyDayCount)
        #expect(savedUser.availableMinutesPerDay == availableMinutesPerDay)
        #expect(savedUser.avatar == .lightGreen)
    }
}
