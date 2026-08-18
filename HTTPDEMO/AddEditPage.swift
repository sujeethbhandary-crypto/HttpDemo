//
//  AddEditPage.swift
//  HTTPDEMO
//
//  Created by Sujeeth Bhandary on 17/08/26.
//

import SwiftUI

struct CreateProductResponse: Decodable {
    let id: Int
}

struct AddEditProduct : Codable {
    let title: String
    let price: Double
    let description: String
}

struct AddEditPage: View {
    @Environment(\.dismiss) private var dismiss
    @Environment(HttpClient.self) private var httpClient
    @State private var title = ""
    @State private var priceValue = ""
    @State private var description = ""
    var productToEdit : Product?
    var isEditing : Bool {
        productToEdit != nil
    }
    var onSave : (Product) -> Void
    var body: some View {
        NavigationStack{
            Form{
                TextField("Title", text: $title)
                TextField("Price", text: $priceValue)
                    .keyboardType(.decimalPad)
                TextField("Description", text: $description)
            }
            .navigationTitle(isEditing ? "Edit Product" : "New Product")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task{
                            if isEditing{
                                await updateProduct()
                            }else{
                                await createProducts()
                            }
                        }
                        
                    }
                }
            }
            .onAppear{
                if let productValues = productToEdit{
                    title = productValues.title
                    priceValue = String(productValues.price)
                    description = productValues.description
                }
            }
        }
        
    }
    private func createProducts() async {
        guard let price = Double(priceValue) else {
            print("Enter a valid price value")
            return
        }
        do{
            let url = URL(string:baseUrl)!
            let newProduct = AddEditProduct(title: title, price :price, description: description)
            let body = try JSONEncoder().encode(newProduct)
            let resource = Resource(url: url, method: .post(data: body), responseType: CreateProductResponse.self)
            let created = try await httpClient.fetch(resource)
            print("Created : \(created)")
            let fullProduct = Product(id: created.id, title: title, price: price, description: description)
            onSave(fullProduct)
            dismiss()
        } catch  {
            print(error.localizedDescription)
        }
    }
    
    private func updateProduct() async {
        guard let productValues = productToEdit else {return}
        guard let priceInDouble = Double(priceValue) else {
            print("Enter a valid number")
            return
        }
        do {
            let url = URL(string:"\(baseUrl)/\(productValues.id)")!
            let updatedData = AddEditProduct(title: title, price: priceInDouble , description: description )
            let body = try JSONEncoder().encode(updatedData)
            let resource = Resource(url: url, method: .put(data: body), responseType: CreateProductResponse.self)
            let updatedRsult = try await httpClient.fetch(resource)
            let fullProduct = Product(id: productValues.id, title: title, price: priceInDouble, description: description)
            onSave(fullProduct)
            dismiss()
        } catch {
            print(error.localizedDescription)
        }
        
        
    }
    
}


#Preview {
    AddEditPage(productToEdit: nil) { _ in }
        .environment(HttpClient())
}
