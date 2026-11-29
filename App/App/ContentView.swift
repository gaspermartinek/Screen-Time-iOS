import SwiftUI
import FamilyControls
import DeviceActivity
import UserNotifications

struct ContentView: View {

    let gold = Color(red: 0.835, green: 0.631, blue: 0.357)
    let background = Color(red: 0.067, green: 0.067, blue: 0.059)

    @AppStorage("dailyLimit") var dailyLimit = 10.5
    @State private var authorized = false
    @State private var status = ""
    @State private var tab = 0

    var body: some View {
        VStack(spacing: 20) {

            HStack {
                Image(systemName: "hourglass")
                    .font(.system(size: 28))
                    .foregroundColor(gold)

                Divider().frame(height: 32)

                VStack(alignment: .leading) {
                    Text("Screen Time")
                        .font(.headline)

                    Text("BY GAŠPER MARTINEK")
                        .font(.system(size: 9))
                        .tracking(2)
                        .foregroundColor(.gray)
                }

                Spacer()
            }
            .padding(16)
            .background(Color.white.opacity(0.05))
            .cornerRadius(20)

            ScrollView {
                VStack(spacing: 24) {

                    if tab == 0 {

                        Text(Date.now.formatted(date: .long, time: .omitted))
                            .font(.caption)
                            .foregroundColor(gold)

                        Text("Digitalna aktivnost.")
                            .font(.largeTitle.bold())

                        ZStack {
                            Circle()
                                .stroke(Color.white.opacity(0.07), lineWidth: 12)

                            VStack(spacing: 10) {
                                Text("--")
                                    .font(.system(size: 48, weight: .bold))

                                Text("DANAŠNJA UPORABA")
                                    .font(.caption)
                                    .tracking(2)
                                    .foregroundColor(.gray)

                                Text("Omejitev: \(dailyLimit, specifier: "%.1f") h")
                                    .foregroundColor(gold)
                            }
                        }
                        .frame(width: 240, height: 240)
                        .padding(20)

                        Button {
                            Task {
                                do {
                                    try await AuthorizationCenter.shared
                                        .requestAuthorization(for: .individual)
                                    authorized = true
                                    status = "Dostop je odobren"
                                } catch {
                                    status = error.localizedDescription
                                }
                            }
                        } label: {
                            Text(authorized ? "Dostop odobren" : "Omogoči Screen Time")
                                .font(.headline)
                                .frame(maxWidth: .infinity)
                                .padding()
                                .background(gold)
                                .foregroundColor(.black)
                                .cornerRadius(16)
                        }

                        Text(status)
                            .font(.caption)
                            .foregroundColor(.gray)

                    } else if tab == 1 {

                        Text("Statistika")
                            .font(.largeTitle.bold())

                        Image(systemName: "chart.bar.xaxis")
                            .font(.system(size: 60))
                            .foregroundColor(gold)

                        Text("Podatki še niso povezani.")
                            .foregroundColor(.gray)

                    } else if tab == 2 {

                        Text("Zgodovina")
                            .font(.largeTitle.bold())

                        Image(systemName: "calendar")
                            .font(.system(size: 60))
                            .foregroundColor(gold)

                        Text("Tedenski pregled")
                            .font(.headline)

                        Text("Ponedeljek – nedelja")
                            .foregroundColor(.gray)

                        Text("Ni shranjenih podatkov.")

                    } else {

                        Text("Nastavitve")
                            .font(.largeTitle.bold())

                        Text("Dnevna omejitev")
                            .foregroundColor(.gray)

                        Text("\(dailyLimit, specifier: "%.1f") h")
                            .font(.system(size: 44, weight: .bold))
                            .foregroundColor(gold)

                        Slider(value: $dailyLimit, in: 1...24, step: 0.5)
                            .tint(gold)

                        Button("Omogoči obvestila") {
                            UNUserNotificationCenter.current()
                                .requestAuthorization(options: [.alert, .sound, .badge]) { _, _ in }
                        }
                        .padding()
                        .foregroundColor(gold)
                    }
                }
                .frame(maxWidth: .infinity)
                .padding(.vertical, 20)
            }

            HStack {
                navButton("Pregled", "house", 0)
                navButton("Statistika", "chart.bar", 1)
                navButton("Zgodovina", "calendar", 2)
                navButton("Nastavitve", "gearshape", 3)
            }
            .padding(.vertical, 15)
            .background(Color.white.opacity(0.04))
            .cornerRadius(24)
        }
        .padding(16)
        .foregroundColor(.white)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(background.ignoresSafeArea())
        .animation(.easeInOut(duration: 0.25), value: tab)
        .onAppear {
            authorized = AuthorizationCenter.shared.authorizationStatus == .approved
        }
    }

    func navButton(_ name: String, _ icon: String, _ index: Int) -> some View {
        Button {
            tab = index
        } label: {
            VStack(spacing: 7) {
                Image(systemName: icon)
                    .font(.system(size: 20))

                Text(name)
                    .font(.system(size: 10))
            }
            .foregroundColor(tab == index ? gold : .gray)
            .frame(maxWidth: .infinity)
        }
    }
}
