//
//  ColorSection.swift
//  Virtual Flash Cards
//
//  Created by Miles  on 1/24/26.
//


import SwiftUI
import SwiftData
import PencilKit

struct ColorSection: Identifiable {
    let id = UUID()
    var sectionName: String
    var colors: [UIColor]
}