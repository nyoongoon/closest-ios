import SwiftUI

struct LoginView: View {
    @EnvironmentObject var authViewModel: AuthViewModel
    @Environment(\.dismiss) private var dismiss

    @State private var email: String = ""
    @State private var password: String = ""
    @State private var showSignUp: Bool = false

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    colors: [Color.blue.opacity(0.1), Color.purple.opacity(0.05)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()

                VStack(spacing: 32) {
                    Spacer()

                    // Logo
                    VStack(spacing: 8) {
                        ZStack {
                            Circle()
                                .fill(Color.blue)
                                .frame(width: 72, height: 72)
                            Image(systemName: "person.2.fill")
                                .font(.system(size: 28))
                                .foregroundColor(.white)
                        }
                        Text("Closest")
                            .font(.system(size: 28, weight: .bold))
                            .foregroundColor(.primary)
                        Text("블로그 이웃 구독 서비스")
                            .font(.system(size: 14))
                            .foregroundColor(.secondary)
                    }

                    // Fields
                    VStack(spacing: 12) {
                        TextField("이메일", text: $email)
                            .keyboardType(.emailAddress)
                            .autocapitalization(.none)
                            .textContentType(.emailAddress)
                            .padding()
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)

                        SecureField("비밀번호", text: $password)
                            .textContentType(.password)
                            .padding()
                            .background(Color(.systemBackground))
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                            .shadow(color: .black.opacity(0.06), radius: 4, x: 0, y: 2)
                    }
                    .padding(.horizontal, 24)

                    if let error = authViewModel.errorMessage {
                        Text(error)
                            .font(.system(size: 13))
                            .foregroundColor(.red)
                            .padding(.horizontal, 24)
                            .multilineTextAlignment(.center)
                    }

                    // Buttons
                    VStack(spacing: 12) {
                        Button {
                            Task {
                                await authViewModel.signIn(email: email, password: password)
                                if authViewModel.isLoggedIn {
                                    dismiss()
                                }
                            }
                        } label: {
                            Group {
                                if authViewModel.isLoading {
                                    ProgressView()
                                        .tint(.white)
                                } else {
                                    Text("로그인")
                                        .font(.system(size: 16, weight: .semibold))
                                }
                            }
                            .frame(maxWidth: .infinity)
                            .frame(height: 50)
                            .background(Color.blue)
                            .foregroundColor(.white)
                            .clipShape(RoundedRectangle(cornerRadius: 12))
                        }
                        .disabled(authViewModel.isLoading || email.isEmpty || password.isEmpty)

                        NavigationLink(destination: SignupView()) {
                            Text("계정이 없으신가요? 회원가입")
                                .font(.system(size: 14))
                                .foregroundColor(.blue)
                        }
                    }
                    .padding(.horizontal, 24)

                    Spacer()
                }
            }
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarLeading) {
                    Button("닫기") { dismiss() }
                }
            }
        }
    }
}
