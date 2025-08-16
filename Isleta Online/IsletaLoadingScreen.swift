import SwiftUI

// MARK: - Протоколы для улучшения расширяемости

protocol ProgressDisplayable {
    var progressPercentage: Int { get }
}

protocol BackgroundProviding {
    associatedtype BackgroundContent: View
    func makeBackground() -> BackgroundContent
}

// MARK: - Расширенная структура загрузки

struct IsletaLoadingOverlay: View, ProgressDisplayable {
    let progress: Double
    @State private var pulse = false
    var progressPercentage: Int { Int(progress * 100) }

    var body: some View {
        GeometryReader { geo in
            ZStack {
                // Фон: logo + затемнение
                Image("logo")
                    .resizable()
                    .scaledToFill()
                    .frame(width: geo.size.width, height: geo.size.height)
                    .clipped()
                    .ignoresSafeArea()
                    .overlay(Color.black.opacity(0.45))

                VStack {
                    Spacer()
                    // Пульсирующий логотип
                    Image("logo")
                        .resizable()
                        .scaledToFit()
                        .frame(width: geo.size.width * 0.38)
                        .scaleEffect(pulse ? 1.02 : 0.82)
                        .shadow(color: .black.opacity(0.25), radius: 16, y: 8)
                        .animation(
                            Animation.easeInOut(duration: 1.1).repeatForever(autoreverses: true),
                            value: pulse
                        )
                        .onAppear { pulse = true }
                        .padding(.bottom, 36)
                    // Прогрессбар и проценты
                    VStack(spacing: 14) {
                        Text("Loading \(progressPercentage)%")
                            .font(.system(size: 24, weight: .medium))
                            .foregroundColor(.white)
                            .shadow(radius: 1)
                        IsletaProgressBar(value: progress)
                            .frame(width: geo.size.width * 0.52, height: 10)
                    }
                    .padding(14)
                    .background(Color.black.opacity(0.22))
                    .cornerRadius(14)
                    .padding(.bottom, geo.size.height * 0.18)
                    Spacer()
                }
                .frame(width: geo.size.width, height: geo.size.height)
            }
        }
    }
}

// MARK: - Фоновые представления

struct IsletaBackground: View, BackgroundProviding {
    func makeBackground() -> some View {
        Image("background")
            .resizable()
            .scaledToFill()
            .ignoresSafeArea()
    }

    var body: some View {
        makeBackground()
    }
}

// MARK: - Индикатор прогресса с анимацией

struct IsletaProgressBar: View {
    let value: Double
    @State private var animationOffset: CGFloat = 0
    @State private var pulseAnimation: CGFloat = 1.0
    @State private var sparkleOffset: CGFloat = 0

    var body: some View {
        GeometryReader { geometry in
            progressContainer(in: geometry)
                .onAppear {
                    startAnimations()
                }
        }
    }

    private func progressContainer(in geometry: GeometryProxy) -> some View {
        ZStack(alignment: .leading) {
            backgroundTrack(height: geometry.size.height)
            progressTrack(in: geometry)
            sparkleEffects(in: geometry)
        }
    }

    private func backgroundTrack(height: CGFloat) -> some View {
        RoundedRectangle(cornerRadius: height / 2)
            .fill(
                LinearGradient(
                    gradient: Gradient(colors: [
                        Color(hex: "#0A0A0A"), Color(hex: "#1A1A1A"), Color(hex: "#0A0A0A"),
                    ]),
                    startPoint: .leading,
                    endPoint: .trailing
                )
            )
            .frame(height: height)
            .overlay(
                RoundedRectangle(cornerRadius: height / 2)
                    .stroke(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color(hex: "#00FFFF").opacity(0.3),
                                Color(hex: "#FF00FF").opacity(0.3),
                                Color(hex: "#00FFFF").opacity(0.3),
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        ),
                        lineWidth: 1.5
                    )
            )
            .shadow(color: Color(hex: "#00FFFF").opacity(0.2), radius: 8, y: 0)
    }

    private func progressTrack(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            // Основной неоновый прогресс
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(colors: [
                            Color(hex: "#00FFFF"),
                            Color(hex: "#0080FF"),
                            Color(hex: "#FF00FF"),
                            Color(hex: "#00FFFF"),
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width, height: height)
                .scaleEffect(y: pulseAnimation)
                .shadow(color: Color(hex: "#00FFFF"), radius: 15, y: 0)
                .shadow(color: Color(hex: "#FF00FF"), radius: 8, y: 0)

            // Движущийся неоновый эффект
            RoundedRectangle(cornerRadius: height / 2)
                .fill(
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: Color.clear, location: 0),
                            .init(color: Color.white.opacity(0.8), location: 0.3),
                            .init(color: Color.white, location: 0.5),
                            .init(color: Color.white.opacity(0.8), location: 0.7),
                            .init(color: Color.clear, location: 1),
                        ]),
                        startPoint: .leading,
                        endPoint: .trailing
                    )
                )
                .frame(width: width * 0.3, height: height * 0.6)
                .offset(x: animationOffset * width - width * 0.15)
                .clipShape(RoundedRectangle(cornerRadius: height / 2))
                .mask(
                    RoundedRectangle(cornerRadius: height / 2)
                        .frame(width: width, height: height)
                        .offset(x: -animationOffset * width + width * 0.15)
                )
        }
        .animation(.easeInOut(duration: 0.3), value: value)
    }

    private func sparkleEffects(in geometry: GeometryProxy) -> some View {
        let width = CGFloat(value) * geometry.size.width
        let height = geometry.size.height

        return ZStack {
            ForEach(0..<6, id: \.self) { index in
                Circle()
                    .fill(
                        RadialGradient(
                            gradient: Gradient(colors: [
                                Color.white,
                                Color(hex: "#00FFFF"),
                                Color.clear,
                            ]),
                            center: .center,
                            startRadius: 0,
                            endRadius: 3
                        )
                    )
                    .frame(width: 6, height: 6)
                    .offset(
                        x: (sparkleOffset + CGFloat(index) * 0.3).truncatingRemainder(
                            dividingBy: 1.0) * width - 3,
                        y: sin(sparkleOffset * 4 + CGFloat(index)) * height * 0.2
                    )
                    .opacity(value > 0.1 ? 0.8 : 0)
                    .scaleEffect(sin(sparkleOffset * 6 + CGFloat(index)) * 0.5 + 1)
            }
        }
        .clipShape(RoundedRectangle(cornerRadius: height / 2))
        .mask(
            RoundedRectangle(cornerRadius: height / 2)
                .frame(width: width, height: height)
        )
    }

    private func startAnimations() {
        // Пульсация прогресс-бара
        withAnimation(
            Animation.easeInOut(duration: 1.5)
                .repeatForever(autoreverses: true)
        ) {
            pulseAnimation = 1.1
        }

        // Движущийся световой эффект
        withAnimation(
            Animation.linear(duration: 2.0)
                .repeatForever(autoreverses: false)
        ) {
            animationOffset = 1.0
        }

        // Искрящиеся частицы
        withAnimation(
            Animation.linear(duration: 3.0)
                .repeatForever(autoreverses: false)
        ) {
            sparkleOffset = 1.0
        }
    }
}

// MARK: - Превью

#Preview("Vertical") {
    IsletaLoadingOverlay(progress: 0.2)
}

#Preview("Horizontal") {
    IsletaLoadingOverlay(progress: 0.2)
        .previewInterfaceOrientation(.landscapeRight)
}
