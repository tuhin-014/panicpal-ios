import SwiftUI

struct CalmNowDisclaimerView: View {
    @Binding var hasAccepted: Bool
    
    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                
                // Header
                VStack(spacing: 12) {
                    Image(systemName: "heart.text.square.fill")
                        .font(.system(size: 50))
                        .foregroundColor(.red)
                    
                    Text("Important Health Notice")
                        .font(.title2)
                        .fontWeight(.bold)
                }
                .frame(maxWidth: .infinity)
                .padding(.top, 30)
                
                // Disclaimer
                VStack(alignment: .leading, spacing: 12) {
                    Text("⚠️ NOT A SUBSTITUTE FOR PROFESSIONAL CARE")
                        .font(.headline)
                        .foregroundColor(.red)
                    
                    Text("CalmNow is a GENERAL WELLNESS APP designed for relaxation and stress relief. It is NOT:")
                        .font(.body)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("✗ A substitute for mental health treatment")
                        Text("✗ A diagnostic tool")
                        Text("✗ A replacement for therapy or counseling")
                        Text("✗ Emergency medical care")
                    }
                    .font(.body)
                    .padding(.leading, 8)
                    
                    Divider()
                    
                    Text("🆘 Emergency Contacts")
                        .font(.headline)
                        .foregroundColor(.red)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("• For medical emergencies: Call 911")
                        Text("• For mental health crisis: Call or text 988")
                        Text("• For immediate help: Go to nearest emergency room")
                    }
                    .font(.body)
                    
                    Divider()
                    
                    Text("💡 What CalmNow Can Help With:")
                        .font(.headline)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("✓ General relaxation and breathing exercises")
                        Text("✓ Grounding techniques for anxiety")
                        Text("✓ Stress management tools")
                        Text("✓ Mindfulness and meditation basics")
                    }
                    .font(.body)
                    .padding(.leading, 8)
                    
                    Divider()
                    
                    Text("📚 Research-Informed Techniques")
                        .font(.headline)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("The techniques in CalmNow are informed by published, peer-reviewed research. You can view the full list of citations in Settings → Medical Sources & References.")
                    }
                    .font(.caption)
                    
                    Divider()
                    
                    Text("📜 By using this app, you acknowledge:")
                        .font(.headline)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("• This is NOT professional medical or mental health advice")
                        Text("• Techniques may help with general wellness but are not guaranteed treatments")
                        Text("• For mental health conditions, consult a qualified professional")
                        Text("• If you're in crisis, contact 988 or 911 immediately")
                        Text("• App features are for general wellness only")
                    }
                    .font(.caption)
                }
                .padding()
                
                // Accept Button
                Button(action: {
                    hasAccepted = true
                    UserDefaults.standard.set(true, forKey: "acceptedCalmNowDisclaimer")
                }) {
                    Text("I Understand — Continue")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.red)
                        .cornerRadius(12)
                }
                .padding(.horizontal)
                .padding(.top, 10)
                
                // Links
                VStack(spacing: 8) {
                    Link("View Privacy Policy", destination: URL(string: "https://vertexlabsolutions.com/privacy")!)
                    Link("Terms of Use", destination: URL(string: "https://www.apple.com/legal/internet-services/itunes/dev/stdeula/")!)
                }
                .font(.caption)
                .foregroundColor(.blue)
                .padding(.bottom, 30)
            }
        }
        .background(Color(.systemBackground))
    }
}

#Preview {
    CalmNowDisclaimerView(hasAccepted: .constant(false))
}
