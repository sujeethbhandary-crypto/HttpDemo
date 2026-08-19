//
//  ProductListViewModel.swift
//  HTTPDEMO
//
//  Created by Sujeeth Bhandary on 19/08/26.
//

import Foundation

@Observable

final class ProductListViewModel {
    var products : [Product] = []
    var isShowingAddPage = false
    var productToEdit : Product?
    var errorMeassage : String?
    
    private let httpClient : HttpClient
    
    init(httpClient : HttpClient){
        self.httpClient = httpClient
    }
    
    @MainActor
    func fetchProducts() async {
        do{
            let url = URL(string:baseUrl)!
            let resource = Resource(url: url, responseType: [Product].self)
            products = try await httpClient.fetch(resource)
        } catch {
            errorMeassage = error.localizedDescription
            print(error.localizedDescription)
        }
    }
    
    @MainActor
    func deleteProduct(at offsets: IndexSet){
        for index in offsets {
            let product = products[index]
            Task {
                await deleteFromServer(id:product.id)
            }
        }
    }
    
    @MainActor
    func deleteFromServer(id:Int) async {
        do{
            let url = URL(string: "\(baseUrl)/\(id)")!
            let resource = Resource(url: url, method: .delete, responseType: Product.self)
            let deleted = try await httpClient.fetch(resource)
            print("producr \(deleted.title) deleted successfully")
        } catch {
            errorMeassage = error.localizedDescription
            print("Error :",error.localizedDescription)
        }
    }
    
    
}
