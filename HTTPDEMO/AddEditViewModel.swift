//
//  AddEditViewModel.swift
//  HTTPDEMO
//
//  Created by Sujeeth Bhandary on 19/08/26.
//

import Foundation

@MainActor
@Observable
final class AddEditViewModel {
    var title = ""
    var priceValue = ""
    var description = ""
    var errorMessage: String?
    var successMessage: String?
    let productToEdit: Product?
    private let httpClient: HttpClient

    var isEditing: Bool {
        productToEdit != nil
    }

    init(httpClient: HttpClient, productToEdit: Product?) {
        self.httpClient = httpClient
        self.productToEdit = productToEdit

        if let productValues = productToEdit {
            title = productValues.title
            priceValue = String(productValues.price)
            description = productValues.description
        }
    }

    func createProduct(onSave: (Product) -> Void) async {
        guard let price = Double(priceValue) else {
            errorMessage = "Enter a valid price value"
            return
        }
        do {
            let url = URL(string: baseUrl)!
            let newProduct = AddEditProduct(title: title, price: price, description: description)
            let body = try JSONEncoder().encode(newProduct)
            let resource = Resource(url: url, method: .post(data: body), responseType: CreateProductResponse.self)
            let created = try await httpClient.fetch(resource)
            successMessage = "Created successfully"
            let fullProduct = Product(id: created.id, title: title, price: price, description: description)
            onSave(fullProduct)
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    func updateProduct(onSave: (Product) -> Void) async {
        guard let productValues = productToEdit else { return }
        guard let priceInDouble = Double(priceValue) else {
            errorMessage = "Enter a valid number"
            return
        }
        do {
            let url = URL(string: "\(baseUrl)/\(productValues.id)")!
            let updatedData = AddEditProduct(title: title, price: priceInDouble, description: description)
            let body = try JSONEncoder().encode(updatedData)
            let resource = Resource(url: url, method: .put(data: body), responseType: CreateProductResponse.self)
            _ = try await httpClient.fetch(resource)
            successMessage = "Updated successfully"
            let fullProduct = Product(id: productValues.id, title: title, price: priceInDouble, description: description)
            onSave(fullProduct)
        } catch {
            errorMessage = error.localizedDescription
        }
    }
}
