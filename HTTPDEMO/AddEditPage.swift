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
    var body: some View {
        NavigationStack{
            Form{
                TextField("Title", text: $title)
                TextField("Price", text: $priceValue)
                    .keyboardType(.decimalPad)
                TextField("Description", text: $description)
            }
            .navigationTitle("New Product")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task{
                            await createProducts()
                           
                        }
                        
                    }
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
            let resource = Resource(url: url, method: .put(data: body), responseType: CreateProductResponse.self)
            let created = try await httpClient.fetch(resource)
            print("Created : \(created)")
            dismiss()
        } catch  {
            print(error.localizedDescription)
        }
    }
    
}


#Preview {
    AddEditPage()
        .environment(HttpClient())
}
