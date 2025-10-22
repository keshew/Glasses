import SwiftUI
import Combine

// MARK: - UserDefaults Manager

final class UserDataManager: ObservableObject {
    static let shared = UserDataManager()
    
    @Published var points: Int {
        didSet { UserDefaults.standard.set(points, forKey: "points") }
    }
    @Published var gamesPlayed: Int {
        didSet { UserDefaults.standard.set(gamesPlayed, forKey: "gamesPlayed") }
    }
    @Published var openedGames: Set<String> {
        didSet { UserDefaults.standard.set(Array(openedGames), forKey: "openedGames") }
    }
    @Published var purchasedItems: Set<String> {
        didSet { UserDefaults.standard.set(Array(purchasedItems), forKey: "purchasedItems") }
    }
    @Published var achievements: Set<String> {
        didSet { UserDefaults.standard.set(Array(achievements), forKey: "achievements") }
    }
    @Published var lastDailyRewardDate: Date? {
        didSet { UserDefaults.standard.set(lastDailyRewardDate, forKey: "lastDailyRewardDate") }
    }
    @Published var firstGame: Bool {
        didSet { UserDefaults.standard.set(firstGame, forKey: "gamesPlayed") }
    }
    private init() {
        firstGame = UserDefaults.standard.bool(forKey: "firstGame")
        points = UserDefaults.standard.integer(forKey: "points")
        gamesPlayed = UserDefaults.standard.integer(forKey: "gamesPlayed")
        openedGames = Set(UserDefaults.standard.stringArray(forKey: "openedGames") ?? [])
        purchasedItems = Set(UserDefaults.standard.stringArray(forKey: "purchasedItems") ?? [])
        achievements = Set(UserDefaults.standard.stringArray(forKey: "achievements") ?? [])
        lastDailyRewardDate = UserDefaults.standard.object(forKey: "lastDailyRewardDate") as? Date
    }
    
    func updateAchievements() {
        var newAchievements = achievements

        if gamesPlayed >= 10 {
            newAchievements.insert("play10")
        }

        if points >= 1000 {
            newAchievements.insert("score1000")
        }
        if points >= 5000 {
            newAchievements.insert("score5000")
        }

        if !purchasedItems.isEmpty {
            newAchievements.insert("buyFirstItem")
        }
        newAchievements.insert("winFirstGame")
        
        if newAchievements != achievements {
            achievements = newAchievements
            UserDefaults.standard.set(Array(achievements), forKey: "achievements")
        }

    }
}

// MARK: - Main Menu ViewModel

final class MainMenuViewModel: ObservableObject {
    @Published var points: Int = 0
    
    private var cancellables = Set<AnyCancellable>()
    private let userData = UserDataManager.shared
    
    init() {
        userData.$points.assign(to: &$points)
    }
}

// MARK: - Main Menu View

import SwiftUI

struct MainMenuView: View {
    @StateObject private var viewModel = MainMenuViewModel()
    @AppStorage("activeTheme") var activeTheme: String = "default"

    var gradientColors: [Color] {
        switch activeTheme {
        case "darkTheme":
            return [Color(red: 25/255, green: 25/255, blue: 25/255), Color(red: 60/255, green: 60/255, blue: 60/255)]
        case "premiumTheme":
            return [Color(red: 120/255, green: 70/255, blue: 180/255), Color(red: 200/255, green: 120/255, blue: 210/255)]
        case "redFrame":
            return [Color(red: 200/255, green: 30/255, blue: 30/255), Color(red: 230/255, green: 90/255, blue: 40/255)]
        case "blueFrame":
            return [Color(red: 20/255, green: 90/255, blue: 200/255), Color(red: 80/255, green: 160/255, blue: 230/255)]
        case "goldFrame":
            return [Color(red: 255/255, green: 215/255, blue: 0/255), Color(red: 255/255, green: 223/255, blue: 70/255)]
        default:
            return [Color(red: 40/255, green: 70/255, blue: 140/255), Color(red: 90/255, green: 110/255, blue: 190/255)]
        }
    }

    var body: some View {
        NavigationStack {
            ZStack {
                LinearGradient(
                    gradient: Gradient(colors: gradientColors),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )
                .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 20) {
                        Text("Glasses game")
                            .font(.largeTitle)
                            .fontWeight(.heavy)
                            .foregroundColor(.white)
                            .padding(.top, 40)
                        
                        Group {
                            NavigationLink(destination: MiniGamesView()) {
                                MenuCard(title: "Mini Games", systemImage: "gamecontroller.fill", color: .orange)
                            }
                            NavigationLink(destination: StoreView()) {
                                MenuCard(title: "Store", systemImage: "cart.fill", color: .green)
                            }
                            NavigationLink(destination: AchievementsView()) {
                                MenuCard(title: "Achievements", systemImage: "rosette", color: .blue)
                            }
                            NavigationLink(destination: DailyRewardView()) {
                                MenuCard(title: "Daily Reward", systemImage: "star.fill", color: .yellow)
                            }
                            NavigationLink(destination: FactsView()) {
                                MenuCard(title: "Facts", systemImage: "lightbulb.fill", color: .pink)
                            }
                        }
                        
                        Spacer()
                    }
                    .padding()
                    .padding(.top)
                }
                
                VStack {
                    HStack {
                        Spacer()
                        Text("Points: \(viewModel.points)")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding(10)
                            .background(Color.white.opacity(0.7))
                            .clipShape(Capsule())
                            .padding()
                    }
                    Spacer()
                }
            }
            .navigationBarHidden(true)
        }
    }
}


struct MenuCard: View {
    let title: String
    let systemImage: String
    let color: Color

    var body: some View {
        HStack {
            Image(systemName: systemImage)
                .font(.title)
                .foregroundColor(.white)
                .padding()

            Text(title)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(.white)

            Spacer()
        }
        .padding()
        .background(
            RoundedRectangle(cornerRadius: 20)
                .fill(LinearGradient(
                    gradient: Gradient(colors: [color.opacity(0.8), color]),
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing))
        )
        .shadow(color: color.opacity(0.4), radius: 10, x: 0, y: 5)
        .frame(maxWidth: .infinity)
        .padding(.horizontal)
    }
}


// MARK: - MiniGames ViewModel and View

import SwiftUI

struct MiniGame: Identifiable {
    let id: String
    let name: String
    let description: String
    let pointsToUnlock: Int
}

final class MiniGamesViewModel: ObservableObject {
    @Published var games: [MiniGame] = [
        MiniGame(id: "game1", name: "Frame Match", description: "Match the frame to head shape", pointsToUnlock: 0),
        MiniGame(id: "game2", name: "Quiz Game", description: "Answer questions about glasses", pointsToUnlock: 0),
        MiniGame(id: "game3", name: "Param Picker", description: "Adjust parameters to match", pointsToUnlock: 0),
        MiniGame(id: "game4", name: "Lens Puzzle", description: "Solve the lens puzzle", pointsToUnlock: 10000),
        MiniGame(id: "game5", name: "Spot the Difference", description: "Find differences in frames", pointsToUnlock: 15000),
        MiniGame(id: "game6", name: "Color Spin", description: "Spin to match colors", pointsToUnlock: 20000),
        MiniGame(id: "game7", name: "Shape Sorter", description: "Sort shapes correctly", pointsToUnlock: 25000),
        MiniGame(id: "game8", name: "Memory Match", description: "Match pairs of glasses", pointsToUnlock: 30000),
        MiniGame(id: "game9", name: "Balance Bet", description: "Place your bets wisely", pointsToUnlock: 40000),
        MiniGame(id: "game10", name: "Lucky Lines", description: "Hit lucky lines for points", pointsToUnlock: 50000)
    ]
    
    @Published var openedGames: Set<String> = UserDataManager.shared.openedGames
    
    func canPlay(game: MiniGame) -> Bool {
        openedGames.contains(game.id) || UserDataManager.shared.points >= game.pointsToUnlock
    }
    
    func unlock(game: MiniGame) {
        guard !openedGames.contains(game.id),
              UserDataManager.shared.points >= game.pointsToUnlock else { return }
        openedGames.insert(game.id)
        UserDataManager.shared.openedGames = openedGames
    }
}

struct MiniGamesView: View {
    @StateObject private var viewModel = MiniGamesViewModel()
    @AppStorage("activeTheme") var activeTheme: String = "default"

    var gradientColors: [Color] {
        switch activeTheme {
        case "darkTheme":
            return [Color(red: 25/255, green: 25/255, blue: 25/255), Color(red: 60/255, green: 60/255, blue: 60/255)]
        case "premiumTheme":
            return [Color(red: 120/255, green: 70/255, blue: 180/255), Color(red: 200/255, green: 120/255, blue: 210/255)]
        case "redFrame":
            return [Color(red: 200/255, green: 30/255, blue: 30/255), Color(red: 230/255, green: 90/255, blue: 40/255)]
        case "blueFrame":
            return [Color(red: 20/255, green: 90/255, blue: 200/255), Color(red: 80/255, green: 160/255, blue: 230/255)]
        case "goldFrame":
            return [Color(red: 255/255, green: 215/255, blue: 0/255), Color(red: 255/255, green: 223/255, blue: 70/255)]
        default:
            return [Color(red: 40/255, green: 70/255, blue: 140/255), Color(red: 90/255, green: 110/255, blue: 190/255)]
        }
    }
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: gradientColors),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            List {
                ForEach(viewModel.games) { game in
                    VStack(alignment: .leading, spacing: 5) {
                        HStack {
                            VStack(alignment: .leading) {
                                Text(game.name)
                                    .font(.headline)
                                    .foregroundColor(.primary)
                                Text(game.description)
                                    .font(.subheadline)
                                    .foregroundColor(.secondary)
                            }

                            Spacer()

                            if viewModel.canPlay(game: game) {
                                if game.id == "game1" {
                                    NavigationLink("") {
                                        FrameMatchGameView()
                                    }
                                    .buttonStyle(.bordered)
                                } else if game.id == "game2" {
                                    NavigationLink("") {
                                        QuizGameView()
                                    }
                                    .buttonStyle(.bordered)
                                } else if game.id == "game3" {
                                    NavigationLink("") {
                                        ParamPickerGameView()
                                    }
                                    .buttonStyle(.bordered)
                                } else {
                                    NavigationLink("") {
                                        GameDetailView(game: game)
                                    }
                                    .buttonStyle(.bordered)
                                }
                            } else {
                                Button("Unlock for \(game.pointsToUnlock) pts") {
                                    viewModel.unlock(game: game)
                                }
                                .disabled(UserDataManager.shared.points < game.pointsToUnlock)
                                .buttonStyle(.borderedProminent)
                            }
                        }
                    }
                    .padding(8)
                    .padding(.horizontal)
                    .background(
                        RoundedRectangle(cornerRadius: 15)
                            .fill(viewModel.canPlay(game: game) ? Color.white.opacity(0.3) : Color.gray.opacity(0.2))
                    )
                    .listRowBackground(Color.clear)
                    .padding(.vertical, 4)
                }
            }
            .listStyle(.plain)
            .navigationTitle("Mini Games")
        }
    }
}

enum HeadShapeParam: String, CaseIterable {
    case oval, round, square, heart

    var matchingFrame: FrameShape {
        switch self {
        case .oval: return .oval
        case .round: return .round
        case .square: return .square
        case .heart: return .catEye
        }
    }
}

import SwiftUI

// Параметры формы головы
struct HeadParameters {
    var width: CGFloat
    var height: CGFloat
    var chinLength: CGFloat
}

// Параметры очков
struct GlassesParameters: Identifiable {
    let id = UUID()
    let name: String
    let width: CGFloat
    let height: CGFloat
    let chinLength: CGFloat
}

struct ParamPickerGameView: View {
    @State private var headParams = HeadParameters(width: 0.6, height: 0.9, chinLength: 0.6)
    @State private var glassesOptions: [GlassesParameters] = [
        GlassesParameters(name: "Classic Oval", width: 0.6, height: 0.9, chinLength: 0.6),
        GlassesParameters(name: "Round Style", width: 0.65, height: 0.85, chinLength: 0.6),
        GlassesParameters(name: "Rectangle", width: 0.6, height: 0.9, chinLength: 0.7),
        GlassesParameters(name: "Cat Eye", width: 0.55, height: 0.95, chinLength: 0.6)
    ]
    @State private var selectedGlasses: GlassesParameters? = nil
    @State private var resultMessage: String? = nil
    @State private var score = 0
    @AppStorage("activeTheme") var activeTheme: String = "default"

    var gradientColors: [Color] {
        switch activeTheme {
        case "darkTheme":
            return [Color(red: 25/255, green: 25/255, blue: 25/255), Color(red: 60/255, green: 60/255, blue: 60/255)]
        case "premiumTheme":
            return [Color(red: 120/255, green: 70/255, blue: 180/255), Color(red: 200/255, green: 120/255, blue: 210/255)]
        case "redFrame":
            return [Color(red: 200/255, green: 30/255, blue: 30/255), Color(red: 230/255, green: 90/255, blue: 40/255)]
        case "blueFrame":
            return [Color(red: 20/255, green: 90/255, blue: 200/255), Color(red: 80/255, green: 160/255, blue: 230/255)]
        case "goldFrame":
            return [Color(red: 255/255, green: 215/255, blue: 0/255), Color(red: 255/255, green: 223/255, blue: 70/255)]
        default:
            return [Color(red: 40/255, green: 70/255, blue: 140/255), Color(red: 90/255, green: 110/255, blue: 190/255)]
        }
    }

    var body: some View {
        ZStack {
                   LinearGradient(
                    gradient: Gradient(colors: gradientColors),
                       startPoint: .topLeading,
                       endPoint: .bottomTrailing
                   )
                   .ignoresSafeArea()
            VStack(spacing: 20) {
                Text("Adjust Head Parameters")
                    .font(.title2)
                    .fontWeight(.bold)
                
                VStack {
                    Text("Width: \(String(format: "%.2f", headParams.width))")
                    Slider(value: $headParams.width, in: 0.4...0.8)
                    Text("Height: \(String(format: "%.2f", headParams.height))")
                    Slider(value: $headParams.height, in: 0.7...1.1)
                    Text("Chin Length: \(String(format: "%.2f", headParams.chinLength))")
                    Slider(value: $headParams.chinLength, in: 0.5...0.9)
                }
                .padding()
                
                Text("Select glasses that best fit:")
                    .font(.headline)
                
                ScrollView(.horizontal, showsIndicators: false) {
                    HStack(spacing: 20) {
                        ForEach(glassesOptions) { glasses in
                            VStack {
                                Text(glasses.name)
                                    .fontWeight(.medium)
                                RoundedRectangle(cornerRadius: 20)
                                    .stroke(selectedGlasses?.id == glasses.id ? Color.blue : Color.gray, lineWidth: 3)
                                    .frame(width: 80, height: 50)
                                    .overlay(
                                        Text("👓")
                                            .font(.largeTitle)
                                    )
                                    .onTapGesture {
                                        selectedGlasses = glasses
                                        checkMatch()
                                    }
                            }
                            .padding()
                            .background(selectedGlasses?.id == glasses.id ? Color.blue.opacity(0.2) : Color.clear)
                            .cornerRadius(10)
                        }
                    }
                }
                .padding()
                
                if let message = resultMessage {
                    Text(message)
                        .font(.title3)
                        .foregroundColor(message == "Correct!" ? .green : .red)
                        .padding()
                }
                
                Text("Score: \(score)")
                    .font(.title3)
                    .fontWeight(.bold)
                
                Button("Next") {
                    nextRound()
                }
                .padding()
                .background(selectedGlasses == nil ? Color.gray : Color.blue)
                .foregroundColor(.white)
                .cornerRadius(12)
                .disabled(selectedGlasses == nil)
                
                Spacer()
            }
            .padding()
        }
    }

    func checkMatch() {
        guard let glasses = selectedGlasses else { return }
        let diff = abs(headParams.width - glasses.width) +
                   abs(headParams.height - glasses.height) +
                   abs(headParams.chinLength - glasses.chinLength)
        if diff < 0.15 {
            resultMessage = "Correct!"
            score += 10
            UserDataManager.shared.points += 10
            UserDataManager.shared.gamesPlayed += 1 // например, после игры
            UserDataManager.shared.updateAchievements()
        } else {
            resultMessage = "Try again!"
        }
    }

    func nextRound() {
        headParams = HeadParameters(
            width: CGFloat.random(in: 0.4...0.8),
            height: CGFloat.random(in: 0.7...1.1),
            chinLength: CGFloat.random(in: 0.5...0.9)
        )
        selectedGlasses = nil
        resultMessage = nil
    }
}


struct SliderWithLabel: View {
    @Binding var value: CGFloat
    let label: String

    var body: some View {
        VStack {
            Text("\(label): \(String(format: "%.2f", value))")
                .font(.subheadline)
            Slider(value: $value, in: 0.4...1.2)
        }
        .padding(.horizontal)
    }
}

// Пример реализации HeadShapeParamView (можно адаптировать)

struct HeadShapeParamView: View {
    let shape: HeadShapeParam

    var body: some View {
        GeometryReader { geo in
            switch shape {
            case .oval:
                RoundedRectangle(cornerRadius: geo.size.width / 2)
                    .fill(Color.purple.opacity(0.7))
            case .round:
                Circle()
                    .fill(Color.orange.opacity(0.7))
            case .square:
                Rectangle()
                    .fill(Color.green.opacity(0.7))
            case .heart:
                HeartShape()
                    .fill(Color.red.opacity(0.7))
            }
        }
    }
}


import SwiftUI

// Модель вопроса с вариантами
struct QuizQuestion: Identifiable {
    let id: UUID = UUID()
    let question: String
    let answers: [String]
    let correctAnswerIndex: Int
}

// ViewModel для викторины
final class QuizGameViewModel: ObservableObject {
    @Published var questions: [QuizQuestion] = [
        QuizQuestion(question: "Which frame style suits an oval face best?",
                     answers: ["Round", "Oval", "Square", "Cat Eye"],
                     correctAnswerIndex: 1),
        QuizQuestion(question: "Who invented bifocal lenses?",
                     answers: ["Thomas Edison", "Benjamin Franklin", "Alexander Graham Bell", "Nikola Tesla"],
                     correctAnswerIndex: 1),
        QuizQuestion(question: "What is the main purpose of glasses?",
                     answers: ["Protection", "Fashion", "Vision correction", "Sports"],
                     correctAnswerIndex: 2),
        QuizQuestion(question: "Which shape frames suit square faces?",
                     answers: ["Round frames", "Square frames", "Oval frames", "Rectangular frames"],
                     correctAnswerIndex: 0),
        QuizQuestion(question: "What material were the earliest glasses made from?",
                     answers: ["Plastic", "Wood", "Horn and tortoiseshell", "Metal"],
                     correctAnswerIndex: 2)
    ]
    
    @Published var currentQuestionIndex: Int = 0
    @Published var score: Int = 0
    @Published var showResult: Bool = false
    @Published var selectedAnswer: Int? = nil
    
    var currentQuestion: QuizQuestion {
        questions[currentQuestionIndex]
    }
    
    func selectAnswer(_ index: Int) {
        selectedAnswer = index
        if index == currentQuestion.correctAnswerIndex {
            score += 10
        }
    }
    
    func nextQuestion() {
        if currentQuestionIndex < questions.count - 1 {
            currentQuestionIndex += 1
            selectedAnswer = nil
        } else {
            showResult = true
            UserDataManager.shared.points += score
            UserDataManager.shared.gamesPlayed += 1 // например, после игры
            UserDataManager.shared.updateAchievements()
        }
    }
    
    func reset() {
        currentQuestionIndex = 0
        score = 0
        selectedAnswer = nil
        showResult = false
    }
}

// Вью игры
struct QuizGameView: View {
    @AppStorage("activeTheme") var activeTheme: String = "default"

    var gradientColors: [Color] {
        switch activeTheme {
        case "darkTheme":
            return [Color(red: 25/255, green: 25/255, blue: 25/255), Color(red: 60/255, green: 60/255, blue: 60/255)]
        case "premiumTheme":
            return [Color(red: 120/255, green: 70/255, blue: 180/255), Color(red: 200/255, green: 120/255, blue: 210/255)]
        case "redFrame":
            return [Color(red: 200/255, green: 30/255, blue: 30/255), Color(red: 230/255, green: 90/255, blue: 40/255)]
        case "blueFrame":
            return [Color(red: 20/255, green: 90/255, blue: 200/255), Color(red: 80/255, green: 160/255, blue: 230/255)]
        case "goldFrame":
            return [Color(red: 255/255, green: 215/255, blue: 0/255), Color(red: 255/255, green: 223/255, blue: 70/255)]
        default:
            return [Color(red: 40/255, green: 70/255, blue: 140/255), Color(red: 90/255, green: 110/255, blue: 190/255)]
        }
    }
    
    @StateObject private var viewModel = QuizGameViewModel()
    
    var body: some View {
        ZStack {
            LinearGradient(gradient: Gradient(colors: gradientColors), startPoint: .topLeading, endPoint: .bottomTrailing)
                .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("Quiz Game")
                    .font(.largeTitle)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(.top, 30)
                
                Text(viewModel.currentQuestion.question)
                    .font(.title2)
                    .foregroundColor(.white)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
                
                VStack(spacing: 16) {
                    ForEach(Array(viewModel.currentQuestion.answers.enumerated()), id: \.offset) { index, answer in
                        Button(action: {
                            guard viewModel.selectedAnswer == nil else { return }
                            viewModel.selectAnswer(index)
                        }) {
                            Text(answer)
                                .foregroundColor(answerButtonColor(at: index))
                                .padding()
                                .frame(maxWidth: .infinity)
                                .background(answerButtonBackground(at: index))
                                .cornerRadius(12)
                        }
                        .disabled(viewModel.selectedAnswer != nil)
                    }
                }
                .padding(.horizontal)
                
                if viewModel.selectedAnswer != nil {
                    Button(action: {
                        viewModel.nextQuestion()
                    }) {
                        Text(viewModel.currentQuestionIndex == viewModel.questions.count - 1 ? "Finish" : "Next")
                            .fontWeight(.semibold)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.yellow)
                            .foregroundColor(.black)
                            .cornerRadius(15)
                    }
                    .padding(.horizontal)
                }
                
                Spacer()
            }
            .padding()
            .alert(isPresented: $viewModel.showResult) {
                Alert(
                    title: Text("Quiz Completed!"),
                    message: Text("Your score: \(viewModel.score)"),
                    dismissButton: .default(Text("Play Again")) {
                        viewModel.reset()
                    }
                )
            }
        }
    }
    
    // Цвет текста кнопки в зависимости от выбора
    private func answerButtonColor(at index: Int) -> Color {
        guard let selected = viewModel.selectedAnswer else { return .white }
        if index == selected {
            return index == viewModel.currentQuestion.correctAnswerIndex ? .black : .black
        } else if index == viewModel.currentQuestion.correctAnswerIndex {
            return .black
        }
        return .white
    }
    
    // Цвет фона кнопки в зависимости от выбора
    private func answerButtonBackground(at index: Int) -> Color {
        guard let selected = viewModel.selectedAnswer else { return Color.black.opacity(0.3) }
        if index == selected {
            return index == viewModel.currentQuestion.correctAnswerIndex ? Color.green.opacity(0.7) : Color.red.opacity(0.7)
        } else if index == viewModel.currentQuestion.correctAnswerIndex {
            return Color.green.opacity(0.7)
        }
        return Color.black.opacity(0.3)
    }
}

// MARK: - GameDetailView Placeholder

struct GameDetailView: View {
    let game: MiniGame
    
    var body: some View {
        Text("Gameplay for \(game.name) coming soon.")
            .navigationTitle(game.name)
            .padding()
    }
}

import SwiftUI

enum HeadShape: String, CaseIterable {
    case oval, round, square, heart
    
    var displayName: String {
        rawValue.capitalized
    }
}

enum FrameShape: String, CaseIterable {
    case oval, round, square, catEye
    
    var displayName: String {
        rawValue.capitalized
    }
}

struct FrameMatchGameView: View {
    @State private var currentHeadShape: HeadShape = HeadShape.allCases.randomElement()!
    @State private var selectedFrame: FrameShape? = nil
    @State private var resultMessage: String? = nil
    @State private var score: Int = 0
    @AppStorage("activeTheme") var activeTheme: String = "default"

    var gradientColors: [Color] {
        switch activeTheme {
        case "darkTheme":
            return [Color(red: 25/255, green: 25/255, blue: 25/255), Color(red: 60/255, green: 60/255, blue: 60/255)]
        case "premiumTheme":
            return [Color(red: 120/255, green: 70/255, blue: 180/255), Color(red: 200/255, green: 120/255, blue: 210/255)]
        case "redFrame":
            return [Color(red: 200/255, green: 30/255, blue: 30/255), Color(red: 230/255, green: 90/255, blue: 40/255)]
        case "blueFrame":
            return [Color(red: 20/255, green: 90/255, blue: 200/255), Color(red: 80/255, green: 160/255, blue: 230/255)]
        case "goldFrame":
            return [Color(red: 255/255, green: 215/255, blue: 0/255), Color(red: 255/255, green: 223/255, blue: 70/255)]
        default:
            return [Color(red: 40/255, green: 70/255, blue: 140/255), Color(red: 90/255, green: 110/255, blue: 190/255)]
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: gradientColors),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()
            
            VStack(spacing: 30) {
                Text("Match the Frame to the Head Shape")
                    .font(.title2).fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding()
                
                Text("Current Head Shape:")
                    .font(.headline)
                    .foregroundColor(.white)
                
                HeadShapeView(shape: currentHeadShape)
                    .frame(width: 150, height: 200)
                    .shadow(radius: 10)
                
                Text("Choose the matching frame:")
                    .font(.headline)
                    .foregroundColor(.white)
                
                HStack(spacing: 20) {
                    ForEach(FrameShape.allCases, id: \.self) { frame in
                        FrameShapeView(shape: frame)
                            .frame(width: 80, height: 100)
                            .shadow(color: selectedFrame == frame ? Color.yellow : Color.clear, radius: 12, x: 0, y: 0)
                            .onTapGesture {
                                guard selectedFrame != frame else { return }
                                selectedFrame = frame
                                checkMatch(selected: frame)
                            }

                            .shadow(color: .black.opacity(0.7), radius: 5, x: 2, y: 2)

                    }
                }
                
                if let result = resultMessage {
                    Text(result)
                        .font(.title3)
                        .fontWeight(.bold)
                        .foregroundColor(result == "Correct!" ? .green : .red)
                }
                
                Text("Score: \(score)")
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .padding(.top, 30)
                
                Button("Next") {
                    nextRound()
                }
                .padding()
                .frame(maxWidth: .infinity)
                .background(selectedFrame == nil ? Color.gray : Color.yellow)
                .foregroundColor(.black)
                .cornerRadius(15)
                .disabled(selectedFrame == nil)
                
                Spacer()
            }
            .padding()
        }
    }
    
    private func checkMatch(selected: FrameShape) {
        let correctFrame: FrameShape = {
            switch currentHeadShape {
            case .oval: return .oval
            case .round: return .round
            case .square: return .square
            case .heart: return .catEye
            }
        }()
        
        if selected == correctFrame {
            resultMessage = "Correct!"
            score += 10
            UserDataManager.shared.points += 10
            UserDataManager.shared.gamesPlayed += 1 // например, после игры
            UserDataManager.shared.updateAchievements()
        } else {
            resultMessage = "Incorrect, try again!"
        }
    }
    
    private func nextRound() {
        currentHeadShape = HeadShape.allCases.randomElement()!
        selectedFrame = nil
        resultMessage = nil
    }
}

struct HeadShapeView: View {
    let shape: HeadShape
    
    var body: some View {
        GeometryReader { geo in
            switch shape {
            case .oval:
                RoundedRectangle(cornerRadius: geo.size.width / 2)
                    .fill(Color.purple.opacity(0.7))
            case .round:
                Circle()
                    .fill(Color.orange.opacity(0.7))
            case .square:
                Rectangle()
                    .fill(Color.green.opacity(0.7))
            case .heart:
                HeartShape()
                    .fill(Color.red.opacity(0.7))
            }
        }
    }
}

struct FrameShapeView: View {
    let shape: FrameShape
    
    var body: some View {
        GeometryReader { geo in
            switch shape {
            case .oval:
                RoundedRectangle(cornerRadius: geo.size.width / 2)
                    .stroke(Color.purple, lineWidth: 4)
            case .round:
                Circle()
                    .stroke(Color.orange, lineWidth: 4)
            case .square:
                Rectangle()
                    .stroke(Color.green, lineWidth: 4)
            case .catEye:
                HeartShape()
                    .stroke(Color.red, lineWidth: 4)
            }
        }
    }
}

// Кастомная фигура сердца
struct HeartShape: Shape {
    func path(in rect: CGRect) -> Path {
        let width = rect.width
        let height = rect.height

        var path = Path()

        path.move(to: CGPoint(x: width/2, y: height))
        path.addCurve(to: CGPoint(x: 0, y: height/4),
                      control1: CGPoint(x: width/2, y: height*3/4),
                      control2: CGPoint(x: 0, y: height/2))
        path.addArc(center: CGPoint(x: width/4, y: height/4),
                    radius: width/4,
                    startAngle: Angle(degrees: 180),
                    endAngle: Angle(degrees: 0),
                    clockwise: false)
        path.addArc(center: CGPoint(x: width*3/4, y: height/4),
                    radius: width/4,
                    startAngle: Angle(degrees: 180),
                    endAngle: Angle(degrees: 0),
                    clockwise: false)
        path.addCurve(to: CGPoint(x: width/2, y: height),
                      control1: CGPoint(x: width, y: height/2),
                      control2: CGPoint(x: width/2, y: height*3/4))
        
        return path
    }
}

// Кастомная фигура CatEye
struct CatEyeShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let center = CGPoint(x: rect.midX, y: rect.midY)
        let _ = rect.width
        let _ = rect.height
        
        path.move(to: CGPoint(x: rect.minX, y: center.y))
        path.addQuadCurve(to: CGPoint(x: rect.maxX, y: center.y),
                          control: CGPoint(x: center.x, y: rect.minY))
        path.addQuadCurve(to: CGPoint(x: rect.minX, y: center.y),
                          control: CGPoint(x: center.x, y: rect.maxY))
        return path
    }
}


// MARK: - Store ViewModel and View

import SwiftUI

struct StoreItem: Identifiable {
    let id: String
    let name: String
    let cost: Int
}

final class StoreViewModel: ObservableObject {
    @Published var items = [
        StoreItem(id: "redFrame", name: "Red Frame", cost: 2000),
        StoreItem(id: "darkTheme", name: "Dark Theme", cost: 5000),
        StoreItem(id: "blueFrame", name: "Blue Frame", cost: 3000),
        StoreItem(id: "goldFrame", name: "Gold Frame", cost: 10000),
        StoreItem(id: "premiumTheme", name: "Premium Theme", cost: 15000)
    ]
    @Published var purchasedItems: Set<String> = UserDataManager.shared.purchasedItems
    @Published var points: Int = UserDataManager.shared.points
    
    @AppStorage("activeTheme") var activeTheme: String = "default"

    func purchase(_ item: StoreItem) {
        guard points >= item.cost, !purchasedItems.contains(item.id) else { return }
        points -= item.cost
        UserDataManager.shared.points = points
        purchasedItems.insert(item.id)
        UserDataManager.shared.purchasedItems = purchasedItems

        switch item.id {
        case "darkTheme", "premiumTheme", "redFrame", "blueFrame", "goldFrame":
            activeTheme = item.id
            UserDefaults.standard.set(activeTheme, forKey: "activeTheme")
        default:
            break
        }

    }
}


struct StoreView: View {
    @StateObject private var viewModel = StoreViewModel()
    @AppStorage("activeTheme") var activeTheme: String = "default"

    var gradientColors: [Color] {
        switch activeTheme {
        case "darkTheme":
            return [Color(red: 25/255, green: 25/255, blue: 25/255), Color(red: 60/255, green: 60/255, blue: 60/255)]
        case "premiumTheme":
            return [Color(red: 120/255, green: 70/255, blue: 180/255), Color(red: 200/255, green: 120/255, blue: 210/255)]
        case "redFrame":
            return [Color(red: 200/255, green: 30/255, blue: 30/255), Color(red: 230/255, green: 90/255, blue: 40/255)]
        case "blueFrame":
            return [Color(red: 20/255, green: 90/255, blue: 200/255), Color(red: 80/255, green: 160/255, blue: 230/255)]
        case "goldFrame":
            return [Color(red: 255/255, green: 215/255, blue: 0/255), Color(red: 255/255, green: 223/255, blue: 70/255)]
        default:
            return [Color(red: 40/255, green: 70/255, blue: 140/255), Color(red: 90/255, green: 110/255, blue: 190/255)]
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: gradientColors),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            List {
                ForEach(viewModel.items) { item in
                    HStack {
                        Text(item.name)
                            .fontWeight(.medium)
                            .foregroundColor(.white)
                        Spacer()

                        if viewModel.purchasedItems.contains(item.id) {
                            if activeTheme == item.id {
                                Text("Equipped")
                                    .fontWeight(.semibold)
                                    .foregroundColor(.white)
                                    .padding(8)
                                    .background(Color.black.opacity(0.7))
                                    .cornerRadius(8)
                            } else {
                                Button(action: {
                                    activeTheme = item.id
                                    UserDefaults.standard.set(activeTheme, forKey: "activeTheme")
                                }) {
                                    Text("Equip")
                                        .fontWeight(.semibold)
                                        .foregroundColor(.white)
                                        .padding(8)
                                        .background(Color.black.opacity(0.7))
                                        .cornerRadius(8)
                                }
                                .buttonStyle(.bordered)
                            }
                        } else {
                            Text("\(item.cost) pts")
                                .foregroundColor(.white)
                            Button("Buy") {
                                viewModel.purchase(item)
                            }
                            .buttonStyle(.borderedProminent)
                            .disabled(viewModel.points < item.cost)
                        }
                    }
                    .padding(.vertical, 8)
                    .listRowBackground(
                        RoundedRectangle(cornerRadius: 10)
                            .fill(Color.white.opacity(0.1))
                    )
                }
            }
            .listStyle(.plain)
            .navigationTitle("Store")
            .toolbar {
                Text("Points: \(viewModel.points)")
                    .fontWeight(.bold)
                    .foregroundColor(.white)
            }
            .padding(.top)
        }
        .preferredColorScheme(activeTheme == "darkTheme" ? .dark : .light)
    }
}

// MARK: - Achievements ViewModel and View

import SwiftUI

struct Achievement: Identifiable {
    let id: String
    let title: String
    let description: String
    let isEarned: Bool
}

final class AchievementsViewModel: ObservableObject {
    @Published var achievements: [Achievement] = []

    init() {
        loadAchievements()
    }

    func loadAchievements() {
        let earnedIds = UserDataManager.shared.achievements
        achievements = [
            Achievement(id: "play10", title: "Play 10 Games", description: "Play 10 games total", isEarned: earnedIds.contains("play10")),
            Achievement(id: "score1000", title: "Score 1000 Points", description: "Accumulate 1000 points", isEarned: earnedIds.contains("score1000")),
            Achievement(id: "dailyStreak3", title: "3-Day Streak", description: "Claim daily reward 3 days in a row", isEarned: earnedIds.contains("dailyStreak3")),
            Achievement(id: "unlockAllGames", title: "Game Master", description: "Unlock all mini games", isEarned: earnedIds.contains("unlockAllGames")),
            Achievement(id: "score5000", title: "Score 5000 Points", description: "Accumulate 5000 points", isEarned: earnedIds.contains("score5000")),
            Achievement(id: "shopSpent1000", title: "Shopaholic", description: "Spend 1000 points in the store", isEarned: earnedIds.contains("shopSpent1000")),
            Achievement(id: "winFirstGame", title: "First Win", description: "Win your first mini game", isEarned: earnedIds.contains("winFirstGame")),
            Achievement(id: "dailyStreak7", title: "7-Day Streak", description: "Claim daily reward 7 days in a row", isEarned: earnedIds.contains("dailyStreak7"))
        ]
    }
}

struct AchievementsView: View {
    @StateObject private var viewModel = AchievementsViewModel()
    @AppStorage("activeTheme") var activeTheme: String = "default"

    var gradientColors: [Color] {
        switch activeTheme {
        case "darkTheme":
            return [Color(red: 25/255, green: 25/255, blue: 25/255), Color(red: 60/255, green: 60/255, blue: 60/255)]
        case "premiumTheme":
            return [Color(red: 120/255, green: 70/255, blue: 180/255), Color(red: 200/255, green: 120/255, blue: 210/255)]
        case "redFrame":
            return [Color(red: 200/255, green: 30/255, blue: 30/255), Color(red: 230/255, green: 90/255, blue: 40/255)]
        case "blueFrame":
            return [Color(red: 20/255, green: 90/255, blue: 200/255), Color(red: 80/255, green: 160/255, blue: 230/255)]
        case "goldFrame":
            return [Color(red: 255/255, green: 215/255, blue: 0/255), Color(red: 255/255, green: 223/255, blue: 70/255)]
        default:
            return [Color(red: 40/255, green: 70/255, blue: 140/255), Color(red: 90/255, green: 110/255, blue: 190/255)]
        }
    }

    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: gradientColors),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(spacing: 15) {
                    Text("Achievements")
                        .font(.largeTitle)
                        .fontWeight(.heavy)
                        .foregroundColor(.white)
                        .padding(.top, 20)

                    ForEach(viewModel.achievements) { achievement in
                        HStack {
                            VStack(alignment: .leading) {
                                Text(achievement.title)
                                    .font(.headline)
                                    .foregroundColor(achievement.isEarned ? .green : .white)
                                Text(achievement.description)
                                    .font(.subheadline)
                                    .foregroundColor(achievement.isEarned ? Color.green.opacity(0.85) : Color.white.opacity(0.7))
                            }
                            Spacer()
                            Image(systemName: achievement.isEarned ? "checkmark.circle.fill" : "circle")
                                .resizable()
                                .frame(width: 28, height: 28)
                                .foregroundColor(achievement.isEarned ? .green : .white.opacity(0.7))
                                .padding(.trailing)
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 15)
                                .fill(achievement.isEarned ? Color.green.opacity(0.2) : Color.white.opacity(0.1))
                                .shadow(color: achievement.isEarned ? Color.green.opacity(0.3) : Color.black.opacity(0.15), radius: 5, x: 0, y: 3)
                        )
                        .padding(.horizontal)
                    }
                }
            }
        }
    }
}

import SwiftUI

final class DailyRewardViewModel: ObservableObject {
    @Published var canClaim: Bool = false
    @Published var points: Int = UserDataManager.shared.points
    @Published var timeRemaining: TimeInterval = 0
    
    private var timer: Timer?
    
    func checkReward() {
        let now = Date()
        if let last = UserDataManager.shared.lastDailyRewardDate {
            let nextClaimDate = Calendar.current.date(byAdding: .day, value: 1, to: last)!
            if now >= nextClaimDate {
                canClaim = true
                timeRemaining = 0
            } else {
                canClaim = false
                timeRemaining = nextClaimDate.timeIntervalSince(now)
                startTimer()
            }
        } else {
            canClaim = true
            timeRemaining = 0
        }
    }
    
    func claimReward() {
        guard canClaim else { return }
        points += 50
        UserDataManager.shared.points = points
        UserDataManager.shared.lastDailyRewardDate = Date()
        canClaim = false
        timeRemaining = 24 * 3600
        startTimer()
    }
    
    private func startTimer() {
        timer?.invalidate()
        timer = Timer.scheduledTimer(withTimeInterval: 1, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            if self.timeRemaining > 0 {
                self.timeRemaining -= 1
            } else {
                self.canClaim = true
                self.timer?.invalidate()
            }
        }
    }
    
    deinit {
        timer?.invalidate()
    }
    
    func timeString() -> String {
        let hours = Int(timeRemaining) / 3600
        let minutes = (Int(timeRemaining) % 3600) / 60
        let seconds = Int(timeRemaining) % 60
        return String(format: "%02d:%02d:%02d", hours, minutes, seconds)
    }
}

struct DailyRewardView: View {
    @StateObject private var viewModel = DailyRewardViewModel()
    @AppStorage("activeTheme") var activeTheme: String = "default"

    var gradientColors: [Color] {
        switch activeTheme {
        case "darkTheme":
            return [Color(red: 25/255, green: 25/255, blue: 25/255), Color(red: 60/255, green: 60/255, blue: 60/255)]
        case "premiumTheme":
            return [Color(red: 120/255, green: 70/255, blue: 180/255), Color(red: 200/255, green: 120/255, blue: 210/255)]
        case "redFrame":
            return [Color(red: 200/255, green: 30/255, blue: 30/255), Color(red: 230/255, green: 90/255, blue: 40/255)]
        case "blueFrame":
            return [Color(red: 20/255, green: 90/255, blue: 200/255), Color(red: 80/255, green: 160/255, blue: 230/255)]
        case "goldFrame":
            return [Color(red: 255/255, green: 215/255, blue: 0/255), Color(red: 255/255, green: 223/255, blue: 70/255)]
        default:
            return [Color(red: 40/255, green: 70/255, blue: 140/255), Color(red: 90/255, green: 110/255, blue: 190/255)]
        }
    }
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: gradientColors),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            VStack(spacing: 30) {
                Text("Daily Reward")
                    .font(.largeTitle)
                    .fontWeight(.heavy)
                    .foregroundColor(.white)
                    .padding(.top, 50)

                if viewModel.canClaim {
                    Button(action: {
                        viewModel.claimReward()
                    }) {
                        Text("Claim 50 Points")
                            .font(.title2)
                            .fontWeight(.bold)
                            .padding()
                            .frame(maxWidth: .infinity)
                            .background(Color.green)
                            .foregroundColor(.white)
                            .cornerRadius(15)
                            .shadow(radius: 10)
                    }
                    .padding(.horizontal)
                    .transition(.scale)
                } else {
                    VStack(spacing: 10) {
                        Text("Next reward in:")
                            .font(.title3)
                            .foregroundColor(.white.opacity(0.85))

                        Text(viewModel.timeString())
                            .font(.system(size: 48, weight: .bold, design: .monospaced))
                            .foregroundColor(.white)
                            .padding(10)
                            .background(Color.white.opacity(0.2))
                            .cornerRadius(12)
                            .shadow(radius: 8)
                    }
                    .padding(.horizontal)
                }

                Text("Current points: \(viewModel.points)")
                    .font(.title3)
                    .fontWeight(.medium)
                    .foregroundColor(.white.opacity(0.9))

                Spacer()
            }
            .padding()
        }
        .onAppear {
            viewModel.checkReward()
        }
    }
}


// MARK: - Facts View

import SwiftUI

struct FactsView: View {
    let facts = [
        "Oval faces suit most frame styles.",
        "Square faces look good with round frames.",
        "Try frames that highlight your strongest features.",
        "Different colors change your style perception.",
        "The first wearable eyeglasses date back to 13th century Italy.",
        "Early glass frames were made from horn, wood, and tortoiseshell.",
        "Most people lose peripheral vision when wearing glasses.",
        "It takes about a week for eyes to adjust to new glasses.",
        "37.1% of glasses wearers own two pairs for different occasions.",
        "Eyeglasses were once considered a status symbol due to their cost.",
        "Benjamin Franklin invented bifocals to solve near and farsightedness.",
        "Wearing someone else's glasses won’t damage your eyes but may cause discomfort.",
        "Over 164 million people in the US wear glasses.",
        "Inuit invented sunglasses 2000 years ago to protect from snow glare.",
        "Colored glasses were used to help colorblind people in the 18th century.",
        "Chinese judges once used sunglasses to emotionally distance themselves in court.",
        "The term “spectacles” comes from Latin “spectare,” meaning 'to observe'.",
        "Modern eyewear mass production began in 1796 in France.",
        "Animals like dogs and horses have been fitted with glasses for vision protection.",
        "NASA made special lenses for astronauts to use in space."
    ]

    @AppStorage("activeTheme") var activeTheme: String = "default"

    var gradientColors: [Color] {
        switch activeTheme {
        case "darkTheme":
            return [Color(red: 25/255, green: 25/255, blue: 25/255), Color(red: 60/255, green: 60/255, blue: 60/255)]
        case "premiumTheme":
            return [Color(red: 120/255, green: 70/255, blue: 180/255), Color(red: 200/255, green: 120/255, blue: 210/255)]
        case "redFrame":
            return [Color(red: 200/255, green: 30/255, blue: 30/255), Color(red: 230/255, green: 90/255, blue: 40/255)]
        case "blueFrame":
            return [Color(red: 20/255, green: 90/255, blue: 200/255), Color(red: 80/255, green: 160/255, blue: 230/255)]
        case "goldFrame":
            return [Color(red: 255/255, green: 215/255, blue: 0/255), Color(red: 255/255, green: 223/255, blue: 70/255)]
        default:
            return [Color(red: 40/255, green: 70/255, blue: 140/255), Color(red: 90/255, green: 110/255, blue: 190/255)]
        }
    }
    
    var body: some View {
        ZStack {
            LinearGradient(
                gradient: Gradient(colors: gradientColors),
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .ignoresSafeArea()

            ScrollView {
                VStack(alignment: .leading, spacing: 20) {
                    Text("Facts about Glasses")
                        .font(.largeTitle)
                        .fontWeight(.heavy)
                        .foregroundColor(.white)
                        .padding(.top, 30)
                        .padding(.bottom, 10)

                    ForEach(facts, id: \.self) { fact in
                        Text("• \(fact)")
                            .font(.title3)
                            .foregroundColor(.white)
                            .padding(.horizontal)
                    }

                    Spacer()
                }
                .padding()
            }
        }
        .navigationBarTitleDisplayMode(.inline)
    }
}

// MARK: - App Entry Point



#Preview {
    MainMenuView()
}
