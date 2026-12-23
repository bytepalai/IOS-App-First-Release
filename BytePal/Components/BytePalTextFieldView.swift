//
//  BytePalTextFieldView.swift
//  BytePal
//
//  Created by Heshan Yodagama on 10/12/20.
//

// Text field with a title. Not compiled in the app
import SwiftUI


// title is above the field, text is where the value goes
struct BytePalTextFieldView: View {
    
    var title: String
    var textFieldPlaceHolder: String
    @Binding var text: String
    
    var body: some View {
        ZStack {
            TransparentRoundedBackgroundView(cornerRadius: cornerRadius)
            
            VStack(alignment: .leading) {
                Text(title)
                    .fontWeight(.semibold)
                    .foregroundColor(.appFontColorBlack)
                TextField(textFieldPlaceHolder, text: $text)
            }
            .padding()
        }
        .frame(height: viewHeight, alignment: .center)
    }
    
    //MARK: constant
    let cornerRadius: CGFloat = 15.0
    let viewHeight: CGFloat = 75
}


// Preview in Xcode
struct BytePalTextFieldView_Previews: PreviewProvider {
    @State static var text = ""
    
    static var previews: some View {
        BytePalTextFieldView(title: "Title", textFieldPlaceHolder: "placeholder", text: $text)
            .previewLayout(.sizeThatFits)
    }
}

// Same name as in TransparentRoundedBackgroundView.swift, adding this file to the target gives a duplicate error
struct TransparentRoundedBackgroundView: View {
    var cornerRadius: CGFloat
    var body: some View {
        RoundedRectangle(cornerRadius: cornerRadius)
            .foregroundColor(.appTranspatentWhite)
    }
}
