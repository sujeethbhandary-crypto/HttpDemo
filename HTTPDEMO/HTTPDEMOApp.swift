//
//  HTTPDEMOApp.swift
//  HTTPDEMO
//
//  Created by Sujeeth Bhandary on 17/08/26.
//

import SwiftUI

@main
struct HTTPDEMOApp: App {
    let httpClient = HttpClient()
    var body: some Scene {
        WindowGroup {
            ContentView(httpClient: httpClient)
                .environment(httpClient)
        }
    }
}
