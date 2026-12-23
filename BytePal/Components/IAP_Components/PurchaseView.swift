//
//  ContentView.swift
//  BytePal
//
//  Created by Paul Ngouchet on 8/24/20.
//  Copyright © 2020 BytePal AI, LLC. All rights reserved.
//

// Screen with the 3 subscriptions, opened by the Upgrade button of the home screen
import Foundation
import SwiftUI
import StoreKit
import Combine

// userID is the BytePal user_id that receives the subscription
struct PurchaseView : View {
    
    // Arguments
    // user_id of the logged in user
    var userID: String?
    
    // Environment Variable
    @Environment(\.presentationMode) var presentationMode
    
    // States
    // true while a purchase is running, blocks the whole screen
    @State private var isDisabled : Bool = false

    var body: some View {
        GeometryReader { geometry in
            ScrollView (showsIndicators: false) {
                VStack {
                    // Read directly from the shared object, so the screen is not redrawn when the products arrive later
                    if ProductsStore.shared.products.count != 0 {
                        Text("Get Premium Membership").font(.title)
                            .fontWeight(.black)
                            .foregroundColor(.primary)
                            .lineLimit(3)
                        Text("Choose one of the packages below")
                            .font(.headline)
                            .foregroundColor(.secondary)
                    }
        
                    self.purchaseButtons(width: geometry.size.width, height: geometry.size.height)
                        .shadow(color: convertHextoRGB(hexColor: "000000").opacity(app_settings.shadow), radius: 6, x: 3, y: 6)
                        
                    //self.aboutText()
                    
                    // Legal text and links, only shown with the products
                    if ProductsStore.shared.products.count != 0 {
                        ZStack{
                            RoundedRectangle(cornerRadius: 25, style: .continuous)
                            .fill(convertHextoRGB(hexColor: "ffffff"))
                            .padding(EdgeInsets(top: 0, leading: 8, bottom: 0, trailing: 0))
                            VStack {
                                self.helperButtons()
                                self.termsText()//.frame(width: UIScreen.main.bounds.size.width)
                                self.dismissButton()

                            }
                            .background(convertHextoRGB(hexColor:"f8f4f4"))
                        }
                        .cornerRadius(20, antialiased: /*@START_MENU_TOKEN@*/true/*@END_MENU_TOKEN@*/)
                        .padding([.leading, .trailing, .bottom])
                        .shadow(color: convertHextoRGB(hexColor: "000000").opacity(app_settings.shadow), radius: 6, x: 3, y: 3)
                    }
                }
                .background(convertHextoRGB(hexColor:"ebf6f5"))
                .frame(width : UIScreen.main.bounds.size.width)
            }.disabled(self.isDisabled)
        }
            .navigationBarTitle("")
            .navigationBarHidden(true)
    }

    // MARK:- View creations

    // One button per subscription, or the network message when there is none
    func purchaseButtons(width: CGFloat, height: CGFloat) -> some View {
        // remake to ScrollView if has more than 2 products because they won't fit on screen.
        VStack {
            if ProductsStore.shared.products.count != 0 {
                // Buying one product, its card is disabled when the subscription is already active
                ForEach(ProductsStore.shared.products, id: \.self) { prod in
                    VStack {
                        PurchaseButton(block: {
                            self.purchaseProduct(userID: self.userID!, skproduct:prod)
                        }, product: prod).disabled(IAPManager.shared.isActive(product:prod))
                        Spacer()
                        Spacer()
                    }
                }
            // No products, either no network or Apple returned nothing
            } else {
                VStack {
                    Image(systemName: "wifi.exclamationmark")
                        .foregroundColor(Color(UIColor.systemGray3))
                        .font(.custom(fontStyle, size: 72))
                        .padding()
                    Text("Unable to load products at this time. Please check your internet connection")
                        .font(.custom(fontStyle, size: 28))
                        .foregroundColor(Color(UIColor.black))
                        .padding()
                }
                    .frame(width: width, height: height)
            }
        }
    }
    
    // Links under the products: terms, restore and privacy
    func helperButtons() -> some View{
        HStack {
            Button(action: {
                self.termsTapped()
            }) {
                Text("Terms of use").font(.footnote)
                    .underline()
                    .foregroundColor(.gray)
            }
            Button(action: {
                self.restorePurchases()
            }) {
                Text("Restore purchases").font(.footnote)
                    .underline()
                    .foregroundColor(.gray)
            }
            Button(action: {
                self.privacyTapped()
            }) {
                Text("Privacy policy").font(.footnote)
                    .underline()
                    .foregroundColor(.gray)
            }
            }.padding()
    }

    // Text of the template this screen comes from, not shown
    func aboutText() -> some View {
        Text("""
                • Unlimited searches
                • 100GB downloads
                • Multiplatform service
                """).font(.subheadline).lineLimit(nil)
    }

    // Legal text of Apple about the renewal
    func termsText() -> some View{
        // Set height to 600 because SwiftUI has bug that multiline text is getting cut even if linelimit is nil.
        VStack {
            Text(terms_text).font(.footnote).lineLimit(nil).padding()
            Spacer()
            }.frame(height: 300)
    }

    // Closes the screen without buying
    func dismissButton() -> some View {
        Button(action: {
            self.dismiss()
        }) {
            Text("Not now").font(.footnote)
                .foregroundColor(.gray)
        }.padding()
    }
    
    // Goes back to the home screen
    private func dismiss() {
        self.presentationMode.wrappedValue.dismiss()
    }


    //MARK:- Actions

    // Restores the purchases of the Apple account, nothing is shown when there is nothing to restore
    func restorePurchases(){

        IAPManager.shared.restorePurchases(success: {
            self.isDisabled = false
            ProductsStore.shared.handleUpdateStore()
            self.dismiss()

        }) { (error) in
            self.isDisabled = false
            ProductsStore.shared.handleUpdateStore()

        }
    }

//    Open url in safari
    
    // Opens the terms of use
    func termsTapped() {
        Utilities.openLink(urlString: links.termsOfUse)
    }

    // Opens the privacy policy
    func privacyTapped() {
        Utilities.openLink(urlString: links.privacyPolicy)
    }

    // Starts the purchase and closes the screen when it worked
    func purchaseProduct(userID: String, skproduct : SKProduct){
        print("did tap purchase product: \(skproduct.productIdentifier)")
        isDisabled = true
        
        // The manager sends this user_id to our server with the receipt
        IAPManager.shared.userID = userID
        IAPManager.shared.purchaseProduct(product: skproduct, success: {
            self.isDisabled = false
            ProductsStore.shared.handleUpdateStore()
            self.dismiss()
        // Cancelled or failed, the user can try again but sees no message
        }) { (error) in
            self.isDisabled = false
            ProductsStore.shared.handleUpdateStore()
        }
    }
}


// Preview in Xcode
struct PurchaseView_Previews: PreviewProvider {
    static var previews: some View {
        PurchaseView(userID: "Zain")
    }
}
