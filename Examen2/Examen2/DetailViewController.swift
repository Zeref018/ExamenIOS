import UIKit

class DetailViewController: UIViewController {

    @IBOutlet weak var posterImageView: UIImageView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var yearLabel: UILabel!
    @IBOutlet weak var directorLabel: UILabel!
    @IBOutlet weak var durationLabel: UILabel!
    @IBOutlet weak var genreLabel: UILabel!
    @IBOutlet weak var countryLabel: UILabel!
    @IBOutlet weak var synopsisLabel: UILabel!

    // Identificador para depurar posibles múltiples instancias (expuesto para imprimir desde el origen)
    let instanceID = UUID().uuidString

    // Almacena el id y dispara la carga siempre que haya valor.
    // Ya protegemos la actualización de UI con pendingDetail y main thread.
    var imdbID: String? {
        didSet {
            print("DetailVC[\(instanceID)] didSet imdbID: \(imdbID ?? "nil")")
            if let id = imdbID {
                loadMovieDetail(for: id)
            }
        }
    }

    // Cache de detalle por si llega antes de que las outlets estén listas
    private var pendingDetail: MovieDetail?

    override func viewDidLoad() {
        super.viewDidLoad()
        print("DetailVC[\(instanceID)] viewDidLoad")
        print("DetailVC[\(instanceID)] imdbID at viewDidLoad: \(imdbID ?? "nil")")

        if let id = imdbID {
            loadMovieDetail(for: id)
        }
    }

    override func viewDidAppear(_ animated: Bool) {
        super.viewDidAppear(animated)
        print("DetailVC[\(instanceID)] viewDidAppear")
        // Fallback por si el imdbID se asignó después de viewDidLoad
        if let id = imdbID,
           (titleLabel.text?.isEmpty ?? true) {
            loadMovieDetail(for: id)
        }

        // Si había un detalle pendiente (llegó antes de que las outlets estuvieran listas), aplícalo ahora
        if let detail = pendingDetail {
            print("DetailVC[\(instanceID)] applying pending detail")
            updateUI(with: detail)
            pendingDetail = nil
        }
    }

    private func loadMovieDetail(for imdb: String) {
        print("DetailVC[\(instanceID)] loadMovieDetail called with imdbID: \(imdb)")
        fetchMovieDetail(imdb: imdb)
    }

    private func fetchMovieDetail(imdb: String) {
        let apiKey = "c701571e"
        let urlString = "https://www.omdbapi.com/?apikey=\(apiKey)&i=\(imdb)&plot=full"
        print("DetailVC[\(instanceID)] fetchMovieDetail url: \(urlString)")
        guard let url = URL(string: urlString) else {
            print("DetailVC[\(instanceID)] Invalid URL for imdbID: \(imdb)")
            return
        }

        URLSession.shared.dataTask(with: url) { [weak self] data, _, error in
            guard let self else { return }
            if let error = error {
                print("DetailVC[\(self.instanceID)] Error fetching movie detail: \(error)")
                return
            }
            guard let data = data else {
                print("DetailVC[\(self.instanceID)] No data received for imdbID: \(imdb)")
                return
            }
            do {
                // Decodificación en background; UI en main
                let detail = try JSONDecoder().decode(MovieDetail.self, from: data)
                DispatchQueue.main.async {
                    print("DetailVC[\(self.instanceID)] Data decoded successfully for imdbID: \(imdb)")
                    // Si las outlets aún no están listas, guarda el detalle para aplicarlo luego
                    if self.isViewLoaded &&
                        self.view.window != nil &&
                        self.titleLabel != nil {
                        self.updateUI(with: detail)
                    } else {
                        self.pendingDetail = detail
                    }
                }
            } catch {
                print("DetailVC[\(self.instanceID)] Error decoding detail: \(error)")
            }
        }.resume()
    }

    private func updateUI(with movie: MovieDetail) {
        print("DetailVC[\(instanceID)] Updating UI with movie: \(movie.Title)")
        titleLabel.text = movie.Title
        yearLabel.text = movie.Year
        directorLabel.text = movie.Director
        durationLabel.text = movie.Runtime
        genreLabel.text = movie.Genre
        countryLabel.text = movie.Country
        synopsisLabel.text = movie.Plot

        posterImageView.loadImage(from: movie.Poster)
    }
}
