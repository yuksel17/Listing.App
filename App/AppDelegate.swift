import UIKit

@main
class AppDelegate: UIResponder, UIApplicationDelegate {

    var window: UIWindow?

    func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        
        let window = UIWindow(frame: UIScreen.main.bounds)
        window.backgroundColor = .systemBackground
        
        let movieListVC = MovieListViewController()
        let navController = UINavigationController(rootViewController: movieListVC)
        
        window.rootViewController = navController
        self.window = window
        window.makeKeyAndVisible()
        
        return true
    }
}
