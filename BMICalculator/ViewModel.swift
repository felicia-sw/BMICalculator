//
//  ViewModel.swift
//  BMICalculator
//
//  Created by Felicia Sword on 12/02/26.
//

// manages state, processes user input, calls the model for calculations, and provides formatted data back to the view

import Foundation
import Combine
import SwiftUI

// why "class" and not "struct"?
// 1. observableObject REQUIRES a class (a protocol rule)
// 2. views need a shared reference (not a copy) so they all see the same data
// 3. we need the object to persist across View re-renders

// @MAINACTOR = "run everything on the main thread"
// UI updates in IOS must happen on the main thread, or the app crashes
// the annotation guarantees that

@MainActor
class BMIViewModel: ObservableObject {
    //    user inputs
    //    Strings, not doubles, because textfield gives us text
    //    we'll convert to numbers when calculating
    @Published var weightText: String = ""
    @Published var heightText: String = ""
    
    //    calculation results
    @Published var bmiValue: Double = 0.0
    @Published var bmiResult: String = ""
    @Published var bmiCategory: String = ""
    
    //    navigation state
    //    using a bool to trigger navigation
    //     when true -> SwiftUI navigate to ResultView
    @Published var showResult: Bool = false
    
    //    History
    @Published var history: [BMIRecord] = []
    
//    user profile
    @Published var profile: UserProfile = UserProfile()
    
//    initializer
//    init = load saved data when the app starts
    init() {
        loadHistory()
        loadProfile()
    }
    
    func calculateBMI(){
//        1. convert text to numbers
        guard let weight = Double(weightText),
              let height = Double(heightText) else {
            bmiResult = "⚠️"
            bmiCategory = "Please enter valid numbers"
            return
        }
//        2. validate numbers
        guard weight > 0, height > 0 else {
            bmiResult = "⚠️"
            bmiCategory = "Value must be greater than 0"
            return
        }
//        3. take model to caluclate
        let model = BMIModel(weight: weight, height: height)
        let value = model.calculateBMI()
//    4. store results
        bmiValue = value
        bmiResult = String(format: "%.1f", value)
        bmiCategory = model.getBMICategory()
//        5. save to history
        let record = BMIRecord(date: Date(), weight: weight, height: height, bmi: value, category: bmiCategory)
        
//        insert(at: 0) to put the newest record at the top of the list
        history.insert(record, at: 0)
        saveHistory()
        
//        trigger navigation to resultView
        showResult = true
    }
    
    func reset(){
        weightText = ""
        heightText = ""
        bmiResult = ""
        bmiCategory = ""
        bmiValue = 0.0
        showResult = false
    }
    
    func deleteRecord(at offsets: IndexSet) {
        history.remove(atOffsets: offsets)
        saveHistory()
    }
    
    func clearHistory(){
        history.removeAll()
        saveHistory()
    }
    
    private func saveHistory(){
//        JSONencoder = convert code -> JSON
        if let data = try? JSONEncoder().encode(history) {
            UserDefaults.standard.set(data, forKey: "bmiHistory")
        }
    }
    
    private func loadHistory(){
        if let data = UserDefaults.standard.data(forKey: "bmiHistory") {
            if let saved = try? JSONDecoder().decode([BMIRecord].self, from: data) {
                history = saved
            }
        }
    }
    
    func saveProfile(){
        if let data = try? JSONEncoder().encode(profile) {
            UserDefaults.standard.set(data, forKey: "userProfile")
        }
    }
    
    private func loadProfile() {
        if let data = UserDefaults.standard.data(forKey: "userProfile"),
           let saved = try? JSONDecoder().decode(UserProfile.self, from: data) {
            profile = saved
        }
    }
}

