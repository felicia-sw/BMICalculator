//
//  Model.swift
//  BMICalculator
//
//  Created by Felicia Sword on 12/02/26.
//

import Foundation

struct BMIModel {
    var weight: Double
    var height: Double
    
    func calculateBMI() -> Double {
        let heightInMeters = height / 100.0
        
        guard heightInMeters > 0 else {
            return 0.0
        }
        
        return weight / (heightInMeters * heightInMeters)
    }
    
    func getBMICategory() -> String {
        let bmi = calculateBMI()
        
        switch bmi {
        case ..<18.5:
            return "Underweight"
        case 18.5..<25.0:
            return "Normal"
        case 30.0..<39.9:
            return "Overweight"
        default:
            return "Obese"
        }
    }
}
// identifiable & codable: protocols
// this struct obey these rules
//identifiable = has a unique id property to tell each row apart.
// codable = can be converted to or from JSON data
struct BMIRecord: Identifiable, Codable {
    var id = UUID()
    let date: Date // all use let because a past calculation is history; it shouldnt be editable.
    let weight: Double
    let height: Double
    let bmi: Double
    let category: String
    
    var formattedData: String {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium // `.medium` | Feb 13, 2026 |
        formatter.timeStyle = .short
        return formatter.string(from: date)
    }
    
    var formattedBMI: String {
        String(format: "%.1f", bmi)
    }
}

enum Gender: String, CaseIterable, Codable {
    case male = "Male"
    case female = "Female"
    case other = "Other"
}

struct UserProfile: Codable {
    var name: String = ""
    var age: String = ""
    var gender: Gender = .male
    var hasName: Bool { // error handling so that to remove spaces from both ends --> " " = just empty
        !name.trimmingCharacters(in: .whitespaces).isEmpty
    }
}

struct HealthTip: Identifiable {
    let id = UUID()
    let icon: String // sf symbol name
    let title: String
    let description: String
}

//a namespace enum; to organize related data
enum HealthTips {
    static func tips(for category: String) -> [HealthTip] {
        switch category {
        case "Underweight":
            return [
                HealthTip(icon: "fork.knife", title: "Eat More Frequently", description: "Try 5-6 smaller meals throughout the day instead"),
                HealthTip(icon: "fish.fill", title: "Nutrient-Dense Foods",
                          description: "Focus on nuts, avocados, whole grains, lean proteins, and healthy fats."),
                HealthTip(icon: "dumbbell.fill", title: "Strength Training",
                          description: "Build muscle mass with resistance exercises 2-3 times per week."),
                HealthTip(icon: "stethoscope.fill", title: "Consult a Doctor",
                          description: "Persistent underweight may indicate an underlying health issue worth checking.")
            ]
        case "Normal":
            return [
                HealthTip(icon: "checkmark.seal.fill", title: "You're on Track!",
                          description: "Your BMI is in the healthy range. Keep up your current lifestyle."),
                HealthTip(icon: "figure.run", title: "Stay Active",
                          description: "Aim for at least 150 minutes of moderate exercise per week."),
                HealthTip(icon: "carrot.fill", title: "Balanced Diet",
                          description: "Continue eating a variety of fruits, vegetables, proteins, and whole grains."),
                HealthTip(icon: "bed.double.fill", title: "Prioritize Sleep",
                          description: "Get 7-9 hours of quality sleep each night for overall health.")
            ]
        case "Overweight":
            return [
                HealthTip(icon: "figure.walk", title: "Increase Activity",
                          description: "Start with 30-minute walks daily and gradually increase intensity."),
                HealthTip(icon: "drop.fill", title: "Stay Hydrated",
                          description: "Drink plenty of water — sometimes thirst is mistaken for hunger."),
                HealthTip(icon: "takeoutbag.and.cup.and.straw.fill", title: "Watch Portions",
                          description: "Use smaller plates and be mindful of serving sizes."),
                HealthTip(icon: "heart.fill", title: "Small Changes Add Up",
                          description: "Even losing 5-10% of body weight can significantly improve health markers.")
            ]
        case "Obese":
            return [
                HealthTip(icon: "stethoscope.fill", title: "See a Professional",
                          description: "A doctor or dietitian can create a personalized plan for you."),
                HealthTip(icon: "figure.pool.swim", title: "Low-Impact Exercise",
                          description: "Swimming, cycling, and walking are gentle on joints while burning calories."),
                HealthTip(icon: "chart.line.downtrend.xyaxis", title: "Set Realistic Goals",
                          description: "Aim for gradual weight loss of 0.5-1 kg per week for sustainable results."),
                HealthTip(icon: "brain.head.profile.fill", title: "Mental Health Matters",
                          description: "Emotional well-being is crucial. Consider mindfulness or support groups.")
            ]
        default:
            return []
        }
    }
}
