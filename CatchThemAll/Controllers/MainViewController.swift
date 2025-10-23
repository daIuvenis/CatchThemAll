//
//  ViewController.swift
//  CatchThemAll
//
//  Created by a.drobot on 22.03.2025.
//

import UIKit

final class MainViewController: UIViewController {
    
    private let headerLabel = UILabel()
    private let emptyFlashImageView = UIImageView()
    private let filledFlashImageView = UIImageView()
    private var pokemonCollectionView: UICollectionView!
    
    private var pokemonsData: PokemonObject?
    private var pokemonDetailsData: [PokemonDetailObject] = []
    private var allPokemons: [PokemonListItem] = []
    private var nextUrl: String?
    private var isLoading = false
    private var isLastPage = false
    private var hasInitialData = false
    
    private let pokeApiConnector = PokeApiConnector()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setUpAllPokemons()
        setUpBackgroundImage()
        setUpHeader()
        setUpPokemonCollectionView()
    }
    
    private func setUpHeader() {
        headerLabel.text = "Know them All"
        headerLabel.font = UIFont(name: "Lato-Bold", size: 24)
        headerLabel.textColor = .label
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(headerLabel)
        
        NSLayoutConstraint.activate([
            headerLabel.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant:  91),
            headerLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24)
        ])
    }
    
    private func setUpBackgroundImage() {
        view.backgroundColor = .white
        
        emptyFlashImageView.image = UIImage(named: "emptyFlash")
        filledFlashImageView.image = UIImage(named: "filledFlash")
        
        [emptyFlashImageView, filledFlashImageView].forEach{
            $0.contentMode = .scaleAspectFill
            $0.alpha = 0.45
            $0.translatesAutoresizingMaskIntoConstraints = false
        }
        
        view.addSubview(filledFlashImageView)
        view.addSubview(emptyFlashImageView)
        
        NSLayoutConstraint.activate([
            filledFlashImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
            emptyFlashImageView.topAnchor.constraint(equalTo: view.topAnchor),
            emptyFlashImageView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            
        ])
        
    }
    
    private func setUpPokemonCollectionView() {
        let layout = UICollectionViewFlowLayout()
        layout.scrollDirection = .vertical
        layout.minimumLineSpacing = 16
        layout.minimumInteritemSpacing = 16
        layout.sectionInset = UIEdgeInsets(top: 0, left: 8, bottom: 0, right: 8)
        
        layout.itemSize = CGSize(width: 160, height: 108)
        
        pokemonCollectionView = UICollectionView(frame: .zero, collectionViewLayout: layout)
        pokemonCollectionView.backgroundColor = .clear
        pokemonCollectionView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(pokemonCollectionView)
        
        pokemonCollectionView.delegate = self
        pokemonCollectionView.dataSource = self
        
        pokemonCollectionView.register(CustomCollectionViewCell.self, forCellWithReuseIdentifier: CustomCollectionViewCell.identifier)
        pokemonCollectionView.register(LoadingCell.self, forCellWithReuseIdentifier: LoadingCell.identifier)
        
        NSLayoutConstraint.activate([
            pokemonCollectionView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            pokemonCollectionView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            pokemonCollectionView.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 16),
            pokemonCollectionView.bottomAnchor.constraint(equalTo: view.bottomAnchor)
        ])
    }
    
    private func openDetailScreen(for pokemon: PokemonDetailObject, with image: UIImage?, name: String) {
        let detailVC = PokemonDetailViewController()
        detailVC.modalPresentationStyle = .fullScreen
        detailVC.dataPokemon = pokemon
        detailVC.pokemonImage = image
        detailVC.pokemonName = name
        
        present(detailVC, animated: true)
    }
    
    private func fetchPokemons(url: String? = nil) async {
        guard !isLoading && !isLastPage else { return }
        
        await MainActor.run {
            isLoading = true
            self.pokemonCollectionView.reloadData()
        }
        
        do {
            let newPokemonsData = try await pokeApiConnector.fetchNextPokemonsPage()
            let newResults = newPokemonsData.results
            
            let isLastPageResponse = newPokemonsData.next == nil || newResults.isEmpty
            
            var validDetails: [PokemonDetailObject] = []
            
            for pokemon in newResults {
                do {
                    let detail = try await pokeApiConnector.getPokemonDetails(name: pokemon.name)
                    validDetails.append(detail)
                } catch {
                    print("Error fetching details for \(pokemon.name): \(error)")
                }
            }
            
            DispatchQueue.main.async {
                self.allPokemons.append(contentsOf: newResults)
                self.pokemonDetailsData.append(contentsOf: validDetails)
                self.isLoading = false
                self.isLastPage = isLastPageResponse
                self.hasInitialData = true
                self.pokemonCollectionView.reloadData()
            }
        } catch {
            print(error)
            DispatchQueue.main.async {
                self.isLoading = false
                self.pokemonCollectionView.reloadData()
            }
        }
    }
    
    private func setUpAllPokemons() {
        Task {
            await fetchPokemons()
        }
    }
    
    private func loadMoreData() {
        Task {
            await fetchPokemons()
        }
    }
    
    private func shouldShowLoadingCell() -> Bool {
        return isLoading && hasInitialData && !isLastPage
    }
    
    private func shouldShowEndOfListCell() -> Bool {
        return !isLoading && isLastPage && hasInitialData
    }
    
}

extension MainViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        var count = allPokemons.count
        
        if shouldShowLoadingCell() || shouldShowEndOfListCell() {
            count += 1
        }
        
        return count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        
        if indexPath.row >= allPokemons.count {
            if shouldShowLoadingCell() {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: LoadingCell.identifier, for: indexPath) as! LoadingCell
                return cell
            }
        }
        
        guard let cell = collectionView.dequeueReusableCell(withReuseIdentifier: CustomCollectionViewCell.identifier, for: indexPath) as? CustomCollectionViewCell,
              allPokemons.indices.contains(indexPath.row),
              pokemonDetailsData.indices.contains(indexPath.row) else {
            return UICollectionViewCell()
        }
        
        let pokemon = allPokemons[indexPath.row]
        let detail = pokemonDetailsData[indexPath.row]
        let abilityNames = detail.abilities.map { $0.ability.name }.joined(separator: " ")
        
        cell.configure(
            with: pokemon.name.uppercased(),
            description: abilityNames,
            image: UIImage(systemName: "questionmark.circle.dashed")!
        )
        
        if let imageUrlString = detail.sprites.other.home.frontDefault,
           let imageUrl = URL(string: imageUrlString) {
            ImageLoader.loadImage(from: imageUrl) { image in
                DispatchQueue.main.async {
                    guard let cell = collectionView.cellForItem(at: indexPath) as? CustomCollectionViewCell else { return }
                    cell.iconImageView.image = image
                }
            }
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
        let thresholdIndex = max(0, allPokemons.count - 3)
        
        if indexPath.row >= thresholdIndex && !isLoading && !isLastPage {
            loadMoreData()
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        guard allPokemons.indices.contains(indexPath.item),
              pokemonDetailsData.indices.contains(indexPath.item) else {
            return
        }
        
        let pokemon = allPokemons[indexPath.item]
        let detail = pokemonDetailsData[indexPath.item]
        
        if let cell = collectionView.cellForItem(at: indexPath) as? CustomCollectionViewCell {
            let image = cell.iconImageView.image
            openDetailScreen(for: detail, with: image, name: pokemon.name)
        } else {
            openDetailScreen(for: detail, with: nil, name: pokemon.name)
        }
    }
}

@available(iOS 17.0, *)
#Preview {
    MainViewController()
}
