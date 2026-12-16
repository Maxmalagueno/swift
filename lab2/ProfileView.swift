import SwiftUI
import PhotosUI

struct ProfileView: View {
    @EnvironmentObject var appState: AppState
    @State private var profile: UserProfile = StorageManager.shared.loadProfile()
    @State private var selectedPhotoItem: PhotosPickerItem?
    
    private var isPhoneValid: Bool {
        PhoneValidator.isValidRussianPhone(profile.phone)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                // 2. Фото из стандартной галереи или случайный emoji
                PhotosPicker(selection: $selectedPhotoItem, matching: .images) {
                    if let data = profile.photoData, let uiImage = UIImage(data: data) {
                        Image(uiImage: uiImage)
                            .resizable()
                            .scaledToFill()
                            .frame(width: 110, height: 110)
                            .clipShape(Circle())
                            .overlay(Circle().stroke(Color.accentColor, lineWidth: 2))
                    } else {
                        ZStack {
                            Circle()
                                .fill(Color.secondary.opacity(0.15))
                                .frame(width: 110, height: 110)
                            Text(profile.fallbackEmoji)
                                .font(.system(size: 52))
                        }
                    }
                }
                .onChange(of: selectedPhotoItem) { newItem in
                    Task {
                        if let data = try? await newItem?.loadTransferable(type: Data.self) {
                            profile.photoData = data
                            StorageManager.shared.saveProfile(profile)
                        }
                    }
                }
                
                // 3. Ограничение на имя и фамилию: 20 символов (лишнее обрезается)
                VStack(alignment: .leading, spacing: 12) {
                    TextField("Имя", text: $profile.firstName)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: profile.firstName) { newValue in
                            if newValue.count > 20 {
                                profile.firstName = String(newValue.prefix(20))
                            }
                            StorageManager.shared.saveProfile(profile)
                        }
                    
                    TextField("Фамилия", text: $profile.lastName)
                        .textFieldStyle(.roundedBorder)
                        .onChange(of: profile.lastName) { newValue in
                            if newValue.count > 20 {
                                profile.lastName = String(newValue.prefix(20))
                            }
                            StorageManager.shared.saveProfile(profile)
                        }
                    
                    // 4. Только русский номер телефона (если не проходит валидацию - красный)
                    VStack(alignment: .leading, spacing: 4) {
                        TextField("Номер телефона (+7... или 8...)", text: $profile.phone)
                            .keyboardType(.phonePad)
                            .padding(8)
                            .foregroundColor(isPhoneValid ? .primary : .red)
                            .overlay(
                                RoundedRectangle(cornerRadius: 6)
                                    .stroke(isPhoneValid ? Color.secondary.opacity(0.3) : Color.red, lineWidth: 1.5)
                            )
                            .onChange(of: profile.phone) { _ in
                                StorageManager.shared.saveProfile(profile)
                            }
                        
                        if !isPhoneValid {
                            Text("Введите корректный российский номер (+7 или 8, 11 цифр)")
                                .font(.caption)
                                .foregroundColor(.red)
                        }
                    }
                    
                    // 5. Заметки - любой текст без ограничений по символам
                    VStack(alignment: .leading, spacing: 6) {
                        Text("Заметки")
                            .font(.subheadline)
                            .foregroundColor(.secondary)
                        
                        TextEditor(text: $profile.notes)
                            .frame(minHeight: 120)
                            .padding(6)
                            .overlay(
                                RoundedRectangle(cornerRadius: 8)
                                    .stroke(Color.secondary.opacity(0.3), lineWidth: 1)
                            )
                            .onChange(of: profile.notes) { _ in
                                StorageManager.shared.saveProfile(profile)
                            }
                    }
                }
            }
            .padding(24)
        }
        .navigationTitle("Профиль")
        .navigationBarTitleDisplayMode(.inline)
        .navigationBarBackButtonHidden(true)
        .toolbar {
            // 6. Слева кнопка выхода (НЕ сбрасывает данные пользователя)
            ToolbarItem(placement: .topBarLeading) {
                Button("Выйти") {
                    appState.logoutWithoutClearing()
                }
            }
            
            // 7. Справа кнопка сброса регистрации (сбрасывает ВСЕ данные)
            ToolbarItem(placement: .topBarTrailing) {
                Button("Сброс", role: .destructive) {
                    appState.resetRegistration()
                }
                .foregroundColor(.red)
            }
        }
    }
}
