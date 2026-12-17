import SwiftUI
import PhotosUI
import UIKit

struct ProfileView: View {
    let onLogout: () -> Void
    let onReset: () -> Void

    @AppStorage("profileFirstName") private var firstName = ""
    @AppStorage("profileLastName") private var lastName = ""
    @AppStorage("profilePhone") private var phone = ""
    @AppStorage("profileNotes") private var notes = ""
    @AppStorage("profilePhotoBase64") private var photoBase64 = ""
    @AppStorage("profileAvatarEmoji") private var avatarEmoji = ""
    @State private var selectedPhoto: PhotosPickerItem?

    private let emojis = ["🦊", "🐼", "🐸", "🐱", "🐻", "🐧", "🦁", "🐨"]
    private var phoneIsValid: Bool {
        phone.isEmpty || ProfileValidator.isValidRussianPhone(phone)
    }

    var body: some View {
        Form {
            Section {
                VStack(spacing: 12) {
                    avatar
                    PhotosPicker(selection: $selectedPhoto, matching: .images) {
                        Label("Выбрать фото", systemImage: "photo")
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 8)
            }
            Section("Личные данные") {
                TextField("Имя", text: $firstName)
                    .onChange(of: firstName) { _, value in
                        if value.count > 20 { firstName = String(value.prefix(20)) }
                    }
                TextField("Фамилия", text: $lastName)
                    .onChange(of: lastName) { _, value in
                        if value.count > 20 { lastName = String(value.prefix(20)) }
                    }
                VStack(alignment: .leading, spacing: 5) {
                    TextField("Номер телефона (+7 или 8)", text: $phone)
                        .keyboardType(.phonePad)
                    if !phoneIsValid {
                        Text("Введите корректный российский номер телефона")
                            .font(.caption)
                            .foregroundStyle(.red)
                    }
                }
            }
            Section("Заметки") {
                TextEditor(text: $notes).frame(minHeight: 140)
            }
        }
        .navigationTitle("Профиль")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarLeading) { Button("Выйти", action: onLogout) }
            ToolbarItem(placement: .topBarTrailing) {
                Button("Сброс", action: onReset).tint(.red)
            }
        }
        .onAppear {
            if avatarEmoji.isEmpty { avatarEmoji = emojis.randomElement() ?? "🙂" }
        }
        .onChange(of: selectedPhoto) { _, item in
            Task {
                guard let data = try? await item?.loadTransferable(type: Data.self),
                      let image = UIImage(data: data),
                      let jpeg = image.jpegData(compressionQuality: 0.75) else { return }
                photoBase64 = jpeg.base64EncodedString()
            }
        }
    }

    @ViewBuilder private var avatar: some View {
        if let data = Data(base64Encoded: photoBase64), let image = UIImage(data: data) {
            Image(uiImage: image).resizable().scaledToFill()
                .frame(width: 132, height: 132).clipShape(Circle())
        } else {
            Text(avatarEmoji.isEmpty ? "🙂" : avatarEmoji)
                .font(.system(size: 76))
                .frame(width: 132, height: 132)
                .background(Color(.secondarySystemBackground), in: Circle())
        }
    }
}

enum ProfileStorage {
    static func clear() {
        ["profileFirstName", "profileLastName", "profilePhone", "profileNotes",
         "profilePhotoBase64", "profileAvatarEmoji"].forEach {
            UserDefaults.standard.removeObject(forKey: $0)
        }
    }
}
