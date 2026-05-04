import SwiftUI
import SwiftData

struct EmergencyView: View {
    @Environment(\.dismiss) private var dismiss
    @Query(sort: \EmergencyContact.sortOrder) private var contacts: [EmergencyContact]

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: CalmSpace.md) {
                    crisisGuidance

                    // 1) Primary all-services emergency (locale-aware)
                    SOSCallButton(
                        title: EmergencyNumbers.primaryEmergencyLabel,
                        subtitle: EmergencyNumbers.primaryEmergencyContext,
                        icon: "phone.fill",
                        background: AppColors.warmCoral,
                        number: EmergencyNumbers.primaryEmergencyNumber
                    )

                    // 2) Mental-health crisis hotline (988 in US, equivalent elsewhere)
                    if let line = EmergencyNumbers.mentalHealthHotline {
                        SOSCallButton(
                            title: line.name,
                            subtitle: line.subtitle,
                            icon: "phone.fill",
                            background: AppColors.deepTeal,
                            number: line.number
                        )
                    }

                    // 3) Crisis Text Line (text-based — for when calling feels impossible)
                    if let line = EmergencyNumbers.crisisTextLine {
                        crisisTextRow(line)
                    }

                    if !contacts.isEmpty {
                        emergencyContactsSection
                    }
                }
                .padding(.horizontal, CalmSpace.xl)
                .padding(.top, CalmSpace.lg)
                .padding(.bottom, CalmSpace.xxxl)
            }
            .background(AppColors.safetyWhite)
            .navigationTitle("Emergency")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button { dismiss() } label: {
                        Image(systemName: "xmark")
                    }
                }
            }
        }
    }

    private var crisisGuidance: some View {
        VStack(alignment: .leading, spacing: CalmSpace.sm) {
            Text("If you're in immediate danger, call \(EmergencyNumbers.primaryEmergencyNumber) now.")
                .font(CalmType.headline)
                .foregroundStyle(.primary)
            Text("If this is a mental-health crisis (panic, suicidal thoughts, urge to harm), the lines below are trained for it and are usually the better first call.")
                .font(CalmType.subheadline)
                .foregroundStyle(AppColors.textSecondary)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(CalmSpace.lg)
        .background(AppColors.warmCoral.opacity(0.08))
        .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
    }

    private func crisisTextRow(_ line: CrisisText) -> some View {
        Button {
            EmergencyNumbers.openText(line)
        } label: {
            HStack(spacing: CalmSpace.md) {
                Image(systemName: "message.fill")
                    .font(.title3)
                    .foregroundStyle(AppColors.deepTeal)
                VStack(alignment: .leading, spacing: 2) {
                    Text(line.label)
                        .font(CalmType.headline)
                        .foregroundStyle(.primary)
                    Text(line.subtitle)
                        .font(CalmType.caption)
                        .foregroundStyle(AppColors.textSecondary)
                }
                Spacer()
                Image(systemName: "arrow.up.right")
                    .font(.caption.bold())
                    .foregroundStyle(AppColors.textSecondary)
            }
            .padding(CalmSpace.lg)
            .background(AppColors.deepTeal.opacity(0.10))
            .clipShape(RoundedRectangle(cornerRadius: CalmRadius.lg))
        }
        .buttonStyle(CalmPressStyle(scale: 0.98))
    }

    private var emergencyContactsSection: some View {
        VStack(alignment: .leading, spacing: CalmSpace.sm) {
            Text("Your emergency contacts")
                .font(CalmType.headline)
                .padding(.top, CalmSpace.md)
            ForEach(contacts) { contact in
                SOSCallButton(
                    title: contact.name,
                    subtitle: contact.phoneNumber,
                    icon: "person.crop.circle.fill",
                    background: AppColors.deepTeal,
                    number: contact.phoneNumber
                )
            }
        }
    }
}
