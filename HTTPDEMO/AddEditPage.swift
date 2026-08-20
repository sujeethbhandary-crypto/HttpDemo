//
//  AddEditPage.swift
//  HTTPDEMO
//
//  Created by Sujeeth Bhandary on 17/08/26.
//

import SwiftUI



struct AddEditPage: View {
    @Environment(\.dismiss) private var dismiss
    @State private var addEditViewModel : AddEditViewModel
    var onSave : (Product) -> Void
    
    @MainActor
    init(httpClient: HttpClient, productToEdit: Product?, onSave: @escaping (Product) -> Void) {
        _addEditViewModel = State(initialValue: AddEditViewModel(httpClient: httpClient, productToEdit: productToEdit))
            self.onSave = onSave
        }
    
    var body: some View {
        NavigationStack{
            Form{
                TextField("Title", text: $addEditViewModel.title)
                TextField("Price", text: $addEditViewModel.priceValue)
                    .keyboardType(.decimalPad)
                TextField("Description", text: $addEditViewModel.description)
            }
            .navigationTitle(addEditViewModel.isEditing ? "Edit Product" : "New Product")
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Save") {
                        Task{
                            if addEditViewModel.isEditing{
                                await addEditViewModel.updateProduct(onSave: onSave)
                                dismiss()
                            }else{
                                await addEditViewModel.createProduct(onSave: onSave)
                                dismiss()
                            }
                        }
                        
                    }
                }
            }
            .alert(addEditViewModel.errorMessage != nil ? "Error" : "Success",isPresented:.constant(addEditViewModel.errorMessage != nil || addEditViewModel.successMessage != nil)){
                Button("Ok"){
                    addEditViewModel.errorMessage = nil
                }
                
            } message: {
                Text(addEditViewModel.errorMessage ?? addEditViewModel.successMessage ?? "")
            }
            }
        }
        
    }




//#Preview {
//    AddEditPage(productToEdit: nil) { _ in }
//        .environment(HttpClient())
//}
