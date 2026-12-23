//
//  BytePalButton.swift
//  BytePal
//
//  Created by Heshan Yodagama on 10/11/20.
//

// Green button with a disabled state. Not compiled in the app
import SwiftUI

// buttonTitle is the text, dissabled turns it gray, buttonTapped runs on a tap
struct BytePalButton: View {
    
    var buttonTitle: String
    @Binding var dissabled: Bool
    var buttonTapped: () -> Void
    
    var body: some View {
        
        GeometryReader(content: { geometry in
            Button(action: {
                buttonTapped()
            }, label: {
                Text(buttonTitle)
                    .foregroundColor(.white)
                    .fontWeight(.semibold)
            })
            .frame(width: geometry.size.width, height: 60, alignment: .center)
            .background(dissabled ? Color.appTransparentGray:Color.appGreen)
            .cornerRadius(cornerRadious, antialiased: true)
            .disabled(dissabled)
            .shadow(radius: dissabled ? 1:50)
            .animation(.easeIn)
        })
    }
    
    //MARK: Constant and methods
    private let cornerRadious: CGFloat = 8
    private let buttonHeight: CGFloat = 60
}

// Preview in Xcode
struct BytePalButton_Previews: PreviewProvider {
    
    static var previews: some View {
        BytePalButton(buttonTitle: "MyButton", dissabled: .constant(true)) {
            print("buttonTapped")
        }
    }
}
