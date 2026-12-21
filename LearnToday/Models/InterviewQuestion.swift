//
//  InterviewQuestion.swift
//  LearnToday
//
//  Created by Eline Tagsip on 11/16/26.
//

import Foundation

// MARK: - Interview Question Model

struct InterviewQuestion: Identifiable, Decodable {
    let id: String
    let question: String
    let tip: String
    let suggestedLength: String
}
