import SwiftUI

struct Loading: View {
    @State private var loadingProgress: CGFloat = 0.0
    
    var body: some View {
        GeometryReader { geometry in
            let width = geometry.size.width
            let height = geometry.size.height
            
            ZStack {
                Image("loadingBG_10")
                    .resizable()
                    .ignoresSafeArea()
                
//                Image(.gameLogo)
//                    .resizable()
//                    .scaledToFit()
//                    .frame(width: width * 0.25)
//                    .position(x: width / 2, y: height / 2)
                
                LoadingBar(progress: loadingProgress)
                    .frame(width: width * 0.4, height: width * 0.05)
                    .position(x: width / 2, y: height * 0.9)
            }
        }
        .onAppear {
            startLoadingAnimation()
        }
    }
    
    private func startLoadingAnimation() {
        withAnimation(.linear(duration: 2.0)) {
            loadingProgress = 1.0
        }
    }
}

struct LoadingBar: View {
    let progress: CGFloat
    
    var body: some View {
        GeometryReader { geometry in
            let verticalPadding = geometry.size.height * 0.075
            let maskHeight = geometry.size.height - (verticalPadding * 2)
            let maskWidth = geometry.size.width - (verticalPadding * 2.5)
            
            ZStack {
                Image("loadingLineBack")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                
                Image("loadingLineFill")
                    .resizable()
                    .scaledToFit()
                    .frame(width: geometry.size.width, height: geometry.size.height)
                    .offset(y: -screenWidth*0.001)
                    .mask(
                        HStack(spacing: 0) {
                            RoundedRectangle(cornerRadius: screenHeight*0.025)
                                .fill(Color.white)
                                .frame(
                                    width: maskWidth * progress,
                                    height: maskHeight
                                )
                                .offset(x: screenWidth*0.001)
                            Spacer(minLength: 0)
                        }
                        .padding(.leading, verticalPadding)
                    )
            }
        }
    }
}

#Preview {
    Loading()
}
