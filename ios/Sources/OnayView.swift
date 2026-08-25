import SwiftUI

// İlk açılışta kullanım şartları onayı
struct OnayView: View {
    @AppStorage("sartlarKabul") private var kabul = false
    @State private var f1 = false
    @State private var f2 = false
    @State private var f3 = false

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 18) {
                    HStack(spacing: 12) {
                        Image(systemName: "leaf.circle.fill")
                            .font(.system(size: 44)).foregroundStyle(.green)
                        VStack(alignment: .leading) {
                            Text("Tarım Doktoru'na Hoş Geldiniz").font(.title3).bold()
                            Text("Başlamadan önce lütfen onaylayın").font(.subheadline).foregroundStyle(.secondary)
                        }
                    }

                    Text("Tarım Doktoru ücretsiz ve tamamen açık kaynaklı bir topluluk projesidir. Yaprak fotoğraflarından hastalık teşhisi telefonunuzda, internetsiz yapılır. Dilerseniz emin olunamayan fotoğrafları topluluğun değerlendirmesine gönderebilirsiniz.")
                        .font(.subheadline)

                    OnayKutusu(isaretli: $f1,
                        metin: "Gönderdiğim fotoğrafların ve topluluk teşhislerinin herkese açık, anonim bir veri seti olarak yayımlanmasını ve açık kaynak yapay zeka modellerinin eğitiminde kullanılmasını kabul ediyorum.")
                    OnayKutusu(isaretli: $f2,
                        metin: "Yalnızca bitki ve yaprak fotoğrafı göndereceğimi; insan, belge veya konu dışı görüntü göndermeyeceğimi taahhüt ediyorum.")
                    OnayKutusu(isaretli: $f3,
                        metin: "Teşhislerin ön değerlendirme olduğunu, kesin tanı ve ilaç için ziraat mühendisine danışmam gerektiğini, uygulama geliştiricilerinin bu teşhislere dayalı kararlardan sorumlu olmadığını anladım.")

                    Link("Katılım şartlarının tamamını oku",
                         destination: URL(string: "https://tarim.spectua.com/sartlar.html")!)
                        .font(.footnote)

                    Button {
                        kabul = true
                    } label: {
                        Text("Onaylıyorum, Başla")
                            .font(.headline)
                            .frame(maxWidth: .infinity, minHeight: 34)
                    }
                    .buttonStyle(.borderedProminent)
                    .disabled(!(f1 && f2 && f3))
                }
                .padding(20)
            }
            .navigationTitle("Katılım Şartları")
            .navigationBarTitleDisplayMode(.inline)
        }
        .tint(.green)
    }
}

struct OnayKutusu: View {
    @Binding var isaretli: Bool
    let metin: String

    var body: some View {
        Button {
            isaretli.toggle()
        } label: {
            HStack(alignment: .top, spacing: 10) {
                Image(systemName: isaretli ? "checkmark.square.fill" : "square")
                    .font(.title3).foregroundStyle(isaretli ? .green : .secondary)
                Text(metin)
                    .font(.footnote).foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
            }
            .padding(12)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(.secondarySystemBackground), in: RoundedRectangle(cornerRadius: 12))
        }
    }
}
