//
//  ViewController.swift
//  LoginApp
//
//  Created by Mananas on 02/12/2026.
//

import UIKit
import FirebaseAuth

class SignInViewController: UIViewController {
    
    @IBOutlet weak var usernameTextField: UITextField!
    @IBOutlet weak var passwordTextField: UITextField!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }

    @IBAction func signIn(_ sender: Any) {
        let username = usernameTextField.text ?? ""
        let password = passwordTextField.text ?? ""
        
        Auth.auth().signIn(withEmail: username, password: password) { [unowned self] authResult, error in
            if let error = error {
                //Mostrar error al usuario
                print(error.localizedDescription)
                return
            }
            //Navegar al Home
            print("User signed in successfully")
            performSegue(withIdentifier: "NavigateToHome", sender: nil)
        }
    }
    
    @IBAction func signUp(_ sender: Any) {
        let email = usernameTextField.text ?? ""
        let password = passwordTextField.text ?? ""
        
        Auth.auth().createUser(withEmail: email, password: password) { [unowned self] authResult, error in
            if let error = error {
                //Mostrar error al usuario
                print(error.localizedDescription)
                return
            }
            
            //Mostrar resultado correcto al usuario
            print("User Created successfully")
        }
    }

}

