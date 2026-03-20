import SwiftUI
import Combine

enum Screen {
    case MENU
    case GAME
    case LEVELS
}

class OrientationManager: ObservableObject {
    @Published var isHorizontalLock = true {
        didSet {
            DispatchQueue.main.async {
                UINavigationController.attemptRotationToDeviceOrientation()
            }
        }
    }
    
    static var shared: OrientationManager = .init()
}

struct RootView: View {
    @State private var isLoading: Bool = true
    @ObservedObject private var nav: NavGuard = NavGuard.shared
    @ObservedObject private var orientationManager: OrientationManager = OrientationManager.shared
    
    var body: some View {
        GeometryReader { geometry in
            ZStack {
                switch nav.currentScreen {
                case .MENU:
                    Menu()
                case .GAME:
                    Game()
                case .LEVELS:
                    Levels()
                }
                
                if isLoading {
                    Loading()
                        .edgesIgnoringSafeArea(.all)
                }
            }
            .frame(width: geometry.size.width, height: geometry.size.height)
        }
        .onAppear {
            OrientationManager.shared.isHorizontalLock = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 2.5) {
                withAnimation {
                    isLoading = false
                }
            }
        }
    }
}

#Preview {
    RootView()
}
