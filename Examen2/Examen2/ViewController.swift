import UIKit

class ViewController: UIViewController, UITableViewDataSource, UITableViewDelegate, UISearchBarDelegate {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var searchBar: UISearchBar!

    var movies: [Movie] = []

    override func viewDidLoad() {
        super.viewDidLoad()

        tableView.dataSource = self
        tableView.delegate = self
        searchBar.delegate = self
    }

    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        if let query = searchBar.text?.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed) {
            fetchMovies(query: query)
        }
        searchBar.resignFirstResponder()
    }

    func fetchMovies(query: String) {
        let apiKey = "c701571e"   // Tu API key
        let urlString = "https://www.omdbapi.com/?apikey=\(apiKey)&s=\(query)"

        guard let url = URL(string: urlString) else { return }

        URLSession.shared.dataTask(with: url) { data, _, error in
            guard let data = data else { return }

            do {
                let result = try JSONDecoder().decode(MovieSearchResult.self, from: data)
                DispatchQueue.main.async {
                    self.movies = result.Search
                    self.tableView.reloadData()
                }
            } catch {
                print("Error decodificando JSON:", error)
            }
        }.resume()
    }

    // MARK: - TableView

    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return movies.count
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {

        let cell = tableView.dequeueReusableCell(withIdentifier: "MovieCell", for: indexPath) as! MovieTableViewCell
        let movie = movies[indexPath.row]

        cell.configure(with: movie)

        return cell
    }

    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        // Con el segue conectado desde la celda, ya no debemos llamar performSegue manualmente.
        // El sistema disparará el segue automáticamente al seleccionar la celda.
        // Si quieres que se vea la selección, puedes dejar la selección o deseleccionarla:
        tableView.deselectRow(at: indexPath, animated: true)
    }

    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Este prepare se llamará cuando el segue se dispare desde la celda.
        // Necesitamos obtener el imdbID de la película seleccionada.
        // 1) Intentamos obtener la celda desde sender y su indexPath.
        // 2) Si no es posible, usamos indexPathForSelectedRow.

        // Obtén el índice seleccionado
        var selectedIndexPath: IndexPath?

        if let cell = sender as? UITableViewCell,
           let indexPath = tableView.indexPath(for: cell) {
            selectedIndexPath = indexPath
        } else {
            selectedIndexPath = tableView.indexPathForSelectedRow
        }

        guard let indexPath = selectedIndexPath else {
            print("No se pudo determinar el indexPath de la celda para el segue.")
            return
        }

        let imdb = movies[indexPath.row].imdbID
        print("Pasando imdbID desde prepare (segue desde celda): \(imdb)")

        // Soporta ambos casos: destino dentro de UINavigationController o directo
        if let navVC = segue.destination as? UINavigationController,
           let detailVC = navVC.topViewController as? DetailViewController {
            detailVC.imdbID = imdb
        } else if let detailVC = segue.destination as? DetailViewController {
            detailVC.imdbID = imdb
        }
    }

}
