//
//  ContentView.swift
//  HTTPDEMO
//
//  Created by Sujeeth Bhandary on 17/08/26.
//

import SwiftUI



struct ContentView: View {
//    @Environment(HttpClient.self) private  var httpClient
    private let httpClient: HttpClient
    @State private var productViewModel : ProductListViewModel
    
    init(httpClient:HttpClient){
        self.httpClient = httpClient
        _productViewModel = State(initialValue: ProductListViewModel(httpClient: httpClient))
    }
    
    
    var body: some View {
        NavigationStack{
            //            List(products) { product in
            //                Text(product.title)
            //
            //            }
            List{
                ForEach(productViewModel.products) { product in
                    Text(product.title)
                        .onTapGesture{
                            productViewModel.productToEdit = product
                            
                        }
                }
                .onDelete(perform: productViewModel.deleteProduct)
            }
            .task {
                await productViewModel.fetchProducts()
            }
            .navigationTitle("Get Filds")
            .toolbar{
                ToolbarItem(placement : .topBarTrailing){
                    Button{
                        productViewModel.isShowingAddPage = true
                    } label : {
                        Image(systemName: "plus")
                    }
                }
            }
            .sheet(isPresented: $productViewModel.isShowingAddPage){
                AddEditPage(httpClient: httpClient,productToEdit: nil){ newproduct in
                    productViewModel.products.append(newproduct)
                }
            }
            
            .sheet(item: $productViewModel.productToEdit) { product in
                AddEditPage(httpClient: httpClient, productToEdit: product) { updatedProduct in
                    if let index = productViewModel.products.firstIndex(where: { $0.id == updatedProduct.id }) {
                        productViewModel.products[index] = updatedProduct
                    }
                }
            }
        }
    }
}

#Preview {
    ContentView(httpClient: HttpClient())
   
}
