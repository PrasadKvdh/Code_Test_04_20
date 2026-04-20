//
//  LoginView.swift
//  WeatherDemo
//
//  Created by Prasad Kukkala on 4/19/26.
//

import SwiftUI

/* Login page shows device passcode screen id device not compatable shows fallback manual login screen
 
 Allows user to Login  with Device passcode to enter into application
 In simulator enter any key to login in Manual login */

struct LoginView: View {
    @State var loginVM: LoginVM = .init()
    @State var email: String = "testUser@gmail.com"
    @State var password: String = ""
    
    var body: some View {
        VStack {
            showLoginView()
        }
    }
    
    @ViewBuilder
    func showLoginView() -> some View {
        switch loginVM.state {
        case .login:
            loginDefaultView
            loginButton
        case .loginInProgress:
            ProgressView()
        case .deviceNotSupported, .loginFailed:
            loginDefaultView
            manualLoginView
        case .loginSuccess:
            //Show App homeView
            EmptyView()
        }
    }
    
    @ViewBuilder
    var loginDefaultView: some View {
         VStack {
             Text("Login Screen")
                 .font(.largeTitle)
                 .padding()
             
             Text("Authentication is required to access App")
                 .font(.subheadline)
                 .padding()
        }
    }
    
    @ViewBuilder
    var loginButton: some View {
        Button("Login") {
            switch loginVM.state {
            case .login:
                loginVM.deviceAuthentication()
            case .deviceNotSupported:
                loginVM.manualAuthentication(email: email, password: password)
            default:
                print("Unsupported case for Login state at button action \(loginVM.state)")
            }
        }
        .frame(width: 100, height: 30)
        .font(.title)
        .buttonStyle(.borderedProminent)
        .padding()
    }
    
    @ViewBuilder
    var manualLoginView: some View {
        TextField("Email", text: $email)
            .textFieldStyle(RoundedBorderTextFieldStyle())
            .padding()
        
        SecureField("Password", text: $password)
            .textFieldStyle(RoundedBorderTextFieldStyle())
            .padding()
        
        if loginVM.state == .loginFailed {
            Text("Please enter correct password and try again...")
                .font(.subheadline)
                .foregroundColor(.red)
                .foregroundStyle(.brown)
                .multilineTextAlignment(.center)
                .padding()
        }
        
        loginButton
    }
}
