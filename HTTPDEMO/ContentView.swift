//
//  ContentView.swift
//  HTTPDEMO
//
//  Created by Sujeeth Bhandary on 17/08/26.
//

import SwiftUI

struct Product : Codable , Identifiable {
    let id: Int
    let title: String
    let price: Double
    let description: String
}

struct ContentView: View {
    @Environment(HttpClient.self) private  var httpClient
    @State private var products: [Product] = []
    @State var isShowingAddPage = false
    
    var body: some View {
        NavigationStack{
//            List(products) { product in
//                Text(product.title)
//
//            }
            List{
                ForEach(products) { product in
                    Text(product.title)
                    
                }
                .onDelete(perform: deleteProduct)
            }
            .task {
                await fetchProducts()
            }
            .navigationTitle("Get Filds")
            .toolbar{
                ToolbarItem(placement : .topBarTrailing){
                    Button{
                        isShowingAddPage = true
                    } label : {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $isShowingAddPage){
                AddEditPage()
            }
        }
    }
    func fetchProducts() async {
        do{
            let url = URL(string:baseUrl)!
            let resource = Resource(url: url, responseType: [Product].self)
            products = try await httpClient.fetch(resource)
        } catch {
            print(error.localizedDescription)
        }
    }
    
    func deleteProduct(at offsets: IndexSet){
        for index in offsets {
            let product = products[index]
            Task {
                await deleteFromServer(id:product.id)
            }
        }
    }
    
    func deleteFromServer(id:Int) async {
        do{
            let url = URL(string: "\(baseUrl)/\(id)")!
            let resource = Resource(url: url, method: .delete, responseType: Product.self)
            let deleted = try await httpClient.fetch(resource)
            print("producr \(deleted.title) deleted successfully")
        } catch {
            print("Error :",error.localizedDescription)
        }
    }
}

#Preview {
    ContentView()
        .environment(HttpClient())
}
