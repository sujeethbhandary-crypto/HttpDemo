//
//  ProductDto.swift
//  HTTPDEMO
//
//  Created by Sujeeth Bhandary on 18/08/26.
//

import Foundation

struct Product : Codable , Identifiable {
    let id: Int
    let title: String
    let price: Double
    let description: String
}

struct CreateProductResponse: Decodable {
    let id: Int
}

struct AddEditProduct : Codable {
    let title: String
    let price: Double
    let description: String
}
