import UIKit

extension UIViewController {
    
    //Basit bilgilendirici veya hatalı Alert penceresi gösterir.
    func showAlert(
        title: String = "Hata",
        message: String,
        actionTitle: String = "Tamam",
        retryAction: (() -> Void)? = nil
    ) {
        let alertController = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        
        if let retryAction = retryAction {
            let retry = UIAlertAction(title: "Yeniden Dene", style: .default) { _ in
                retryAction()
            }
            alertController.addAction(retry)
            
            let cancel = UIAlertAction(title: "Vazgeç", style: .cancel)
            alertController.addAction(cancel)
        } else {
            let action = UIAlertAction(title: actionTitle, style: .default)
            alertController.addAction(action)
        }
        
        present(alertController, animated: true)
    }
}
