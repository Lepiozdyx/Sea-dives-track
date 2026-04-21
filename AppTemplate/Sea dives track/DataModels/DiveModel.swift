import SwiftData
import Foundation

@Model
class DiveModel {
    var id = UUID()
    
    var date: Date
    var location: String
    var depth: Int
    var duration: Int
    var temperature: Double
    var visability: Int
    
    var feeling: Feeling
    var whatDidSee: [WhatDidSee]
    var notes: String?
    
    init(id: UUID = UUID(), date: Date, location: String, depth: Int, duration: Int, temperature: Double, visability: Int, feeling: Feeling, whatDidSee: [WhatDidSee], notes: String? = nil) {
        self.id = id
        self.date = date
        self.location = location
        self.depth = depth
        self.duration = duration
        self.temperature = temperature
        self.visability = visability
        self.feeling = feeling
        self.whatDidSee = whatDidSee
        self.notes = notes
    }
}

enum Feeling: String, CaseIterable, Codable {
    case awe, calm, anxiety, excitement, meditation, neutral
}

enum WhatDidSee: String, CaseIterable, Codable {
    case clownfish, seaTurtle, mantaRay, octopus, dolphin, whaleShark, jellyfish, seahorse, morayEel, lionfish, barracuda, stingray
}
