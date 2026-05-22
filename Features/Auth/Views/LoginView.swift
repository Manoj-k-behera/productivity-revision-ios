import SwiftUI

struct LoginView: View {
    @EnvironmentObject var appState: AppState
    @State private var isLoading = false
    @State private var errorMessage = ""
    
    @State private var isLoginMode = true
    @State private var email = ""
    @State private var password = ""
    @State private var name = ""
    
    var body: some View {
        ZStack {
            ColorTheme.background.ignoresSafeArea()
            
            ScrollView {
                VStack(spacing: 30) {
                    Spacer(minLength: 50)
                    
                    Image(systemName: "lock.shield.fill")
                        .resizable()
                        .scaledToFit()
                        .frame(width: 80, height: 80)
                        .foregroundColor(ColorTheme.accent)
                    
                    VStack(spacing: 8) {
                        Text(isLoginMode ? "Welcome Back" : "Create Account")
                            .font(.largeTitle)
                            .fontWeight(.bold)
                        
                        Text("Organize your goals, master your revisions.")
                            .font(.subheadline)
                            .foregroundColor(ColorTheme.secondaryText)
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    
                    Picker("Auth Mode", selection: $isLoginMode) {
                        Text("Login").tag(true)
                        Text("Register").tag(false)
                    }
                    .pickerStyle(SegmentedPickerStyle())
                    .padding(.horizontal, 30)
                    
                    VStack(spacing: 15) {
                        if !isLoginMode {
                            TextField("Full Name", text: $name)
                                .padding()
                                .background(ColorTheme.secondaryBackground)
                                .cornerRadius(10)
                        }
                        
                        TextField("Email Address", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .padding()
                            .background(ColorTheme.secondaryBackground)
                            .cornerRadius(10)
                        
                        SecureField("Password", text: $password)
                            .padding()
                            .background(ColorTheme.secondaryBackground)
                            .cornerRadius(10)
                    }
                    .padding(.horizontal, 30)
                    
                    if !errorMessage.isEmpty {
                        Text(errorMessage)
                            .foregroundColor(.red)
                            .font(.footnote)
                            .padding(.horizontal, 30)
                    }
                    
                    Button(action: {
                        Task {
                            await handleAuth()
                        }
                    }) {
                        HStack {
                            if isLoading {
                                ProgressView()
                                    .progressViewStyle(CircularProgressViewStyle(tint: .white))
                            } else {
                                Text(isLoginMode ? "Sign In" : "Sign Up")
                                    .fontWeight(.semibold)
                            }
                        }
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(ColorTheme.accent)
                        .foregroundColor(.white)
                        .cornerRadius(15)
                    }
                    .disabled(isLoading || email.isEmpty || password.isEmpty || (!isLoginMode && name.isEmpty))
                    .padding(.horizontal, 30)
                    
                    Button(action: {
                        Task {
                            await loginAnonymously()
                        }
                    }) {
                        Text("Continue Anonymously")
                            .font(.footnote)
                            .foregroundColor(.gray)
                    }
                    .padding(.top, 10)
                    
                    Spacer(minLength: 50)
                }
            }
        }
    }
    
    private func handleAuth() async {
        isLoading = true
        errorMessage = ""
        do {
            if isLoginMode {
                try await FirebaseService.shared.signIn(email: email, password: password)
                // Down-sync data for existing accounts
                try await FirebaseService.shared.fetchRemoteData()
            } else {
                try await FirebaseService.shared.signUp(email: email, password: password, name: name)
            }
            DispatchQueue.main.async {
                appState.isLoggedIn = true
            }
        } catch {
            DispatchQueue.main.async {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
    
    private func loginAnonymously() async {
        isLoading = true
        errorMessage = ""
        do {
            try await FirebaseService.shared.signInAnonymously()
            DispatchQueue.main.async {
                appState.isLoggedIn = true
            }
        } catch {
            DispatchQueue.main.async {
                errorMessage = error.localizedDescription
                isLoading = false
            }
        }
    }
}
