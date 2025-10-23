//
//  PokemonDetailViewController.swift
//  CatchThemAll
//
//  Created by a.drobot on 27.03.2025.
//

import UIKit

class PokemonDetailViewController: UIViewController {
    
    private let backButton = UIButton()
    private let headerLabel = UILabel()
    private let pokemonImageView = UIImageView()
    private let navigationButtonStackView = UIStackView()
    private let buttonUnderlineView = UIView()
    private let activityIndicator = UIActivityIndicatorView(style: .large)
    private let scrollView = UIScrollView()
    private let movesСontentView = UIView()
    
    private var aboutSectionStackView = UIStackView()
    private var statsSectionStackView = UIStackView()
    private var evolutionSectionStackView = UIStackView()
    private var movesSectionStackView = UIStackView()
    
    
    var dataPokemon: PokemonDetailObject? {
        didSet {
            guard let data = dataPokemon, let name = pokemonName else { return }
            CacheManager.shared.cache(data, key: name)
        }
    }
    
    var dataMove: [MoveObject] = [] {
        didSet {
            guard !dataMove.isEmpty, let name = pokemonName else { return }
            CacheManager.shared.cache(dataMove, key: "\(name)_moves")
            self.updateMovesUI()
        }
    }
    
    var pokemonName: String!
    var pokemonImage: UIImage?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupBackButton()
        setupHeaderLabel()
        setupPokemonImage()
        setupNavigationButton()
        setupAboutNavigationView()
        setupStatsStackView()
        setupEvolutionsStackView()
        setupMovesStackView()
        setupActivityIndicator()
    }
    
    @objc func backButtonTapped() {
        dismiss(animated: true)
    }
    
    @objc func handleNavigationButtonTap(_ sender: UIButton) {
        guard let index = navigationButtonStackView.arrangedSubviews.firstIndex(of: sender) else { return }
        
        updateSelectedButton(at: index)
    }
    
    private func setupBackButton() {
        view.backgroundColor = .white
        
        backButton.setImage(UIImage(systemName: "arrow.left"), for: .normal)
        backButton.tintColor = .black
        backButton.addTarget(self, action: #selector(backButtonTapped), for: .touchUpInside)
        backButton.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(backButton)
        
        NSLayoutConstraint.activate([
            backButton.topAnchor.constraint(equalTo: view.safeAreaLayoutGuide.topAnchor, constant: 21),
            backButton.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
        ])
    }
    
    private func setupHeaderLabel() {
        headerLabel.text = pokemonName.capitalized
        headerLabel.font = UIFont(name: "Lato-Bold", size: 24)
        headerLabel.numberOfLines = 0
        headerLabel.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(headerLabel)
        
        NSLayoutConstraint.activate([
            headerLabel.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            headerLabel.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            headerLabel.topAnchor.constraint(equalTo: backButton.bottomAnchor, constant: 54),
        ])
    }
    
    private func setupPokemonImage() {
        pokemonImageView.image = pokemonImage
        pokemonImageView.contentMode = .scaleAspectFill
        pokemonImageView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(pokemonImageView)
        
        NSLayoutConstraint.activate([
            pokemonImageView.centerXAnchor.constraint(equalTo: view.centerXAnchor),
            pokemonImageView.topAnchor.constraint(equalTo: headerLabel.bottomAnchor, constant: 40),
            pokemonImageView.widthAnchor.constraint(equalToConstant: 145),
            pokemonImageView.heightAnchor.constraint(equalToConstant: 200),
        ])
    }
    
    private func setupNavigationButton() {
        buttonUnderlineView.backgroundColor = .systemGray4
        buttonUnderlineView.translatesAutoresizingMaskIntoConstraints = false
        
        view.addSubview(buttonUnderlineView)
        
        navigationButtonStackView.axis = .horizontal
        navigationButtonStackView.distribution = .fillEqually
        navigationButtonStackView.translatesAutoresizingMaskIntoConstraints = false
        
        [NavigationButton.about, .stats, .evolutions, .moves].forEach { buttonType in
            let button = createButton(with: buttonType, action: #selector(handleNavigationButtonTap))
            navigationButtonStackView.addArrangedSubview(button)
        }
        
        view.addSubview(navigationButtonStackView)
        
        NSLayoutConstraint.activate([
            navigationButtonStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 24),
            navigationButtonStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -24),
            navigationButtonStackView.topAnchor.constraint(equalTo: pokemonImageView.bottomAnchor, constant: 34),
            
            buttonUnderlineView.leadingAnchor.constraint(equalTo: navigationButtonStackView.leadingAnchor),
            buttonUnderlineView.trailingAnchor.constraint(equalTo: navigationButtonStackView.trailingAnchor),
            buttonUnderlineView.heightAnchor.constraint(equalToConstant: 1),
            buttonUnderlineView.topAnchor.constraint(equalTo: navigationButtonStackView.bottomAnchor)
        ])
        
        updateSelectedButton(at: 0)
    }
    
    private func setupAboutNavigationView() {
        aboutSectionStackView = createVerticalStackView()
        aboutSectionStackView.isHidden = false
        
        view.addSubview(aboutSectionStackView)
        
        let sections: [AboutSection] = [.height, .weight, .power, .attack, .damage]
        
        sections.forEach { section in
            let nameLabel = createLabel(with: section.title, color: .black)
            let valueLabel = createLabel(with: getFormattedValueAboutSection(for: section), color: .gray)
            
            nameLabel.setContentCompressionResistancePriority(.required, for: .horizontal)
            valueLabel.textAlignment = .left
            
            let stackView = createHorizontalStackView()
            
            stackView.addArrangedSubview(nameLabel)
            stackView.addArrangedSubview(valueLabel)
            
            aboutSectionStackView.addArrangedSubview(stackView)
        }
        
        NSLayoutConstraint.activate([
            aboutSectionStackView.topAnchor.constraint(equalTo: navigationButtonStackView.bottomAnchor, constant: 29),
            aboutSectionStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 37),
            aboutSectionStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -37)
        ])
    }
    
    private func setupStatsStackView() {
        statsSectionStackView = createVerticalStackView()
        
        view.addSubview(statsSectionStackView)
        
        guard let data = dataPokemon else { return }
        
        data.stats.forEach { stat in
            let stackView = createHorizontalStackView()
            
            
            let nameLabel = createLabel(with: (stat.stat.name).capitalized, color: .black)
            let valueLabel = createLabel(with: String(stat.baseStat), color: .gray)
            
            stackView.addArrangedSubview(nameLabel)
            stackView.addArrangedSubview(valueLabel)
            
            statsSectionStackView.addArrangedSubview(stackView)
        }
        
        NSLayoutConstraint.activate([
            statsSectionStackView.topAnchor.constraint(equalTo: navigationButtonStackView.bottomAnchor, constant: 29),
            statsSectionStackView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 37),
            statsSectionStackView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -37)
        ])
    }
    
    private func setupEvolutionsStackView() {
        evolutionSectionStackView = createVerticalStackView()
        
        view.addSubview(evolutionSectionStackView)
        
    }
    
    private func setupMovesStackView() {
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        NSLayoutConstraint.activate([
            scrollView.topAnchor.constraint(equalTo: navigationButtonStackView.bottomAnchor, constant: 29),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor, constant: -16),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor, constant: 37),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor, constant: -37)
        ])
        
        movesСontentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(movesСontentView)
        
        NSLayoutConstraint.activate([
            movesСontentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            movesСontentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            movesСontentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            movesСontentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            movesСontentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor)
        ])
        
        movesSectionStackView = createVerticalStackView()
        movesСontentView.addSubview(movesSectionStackView)
        
        NSLayoutConstraint.activate([
            movesSectionStackView.topAnchor.constraint(equalTo: movesСontentView.topAnchor),
            movesSectionStackView.bottomAnchor.constraint(equalTo: movesСontentView.bottomAnchor),
            movesSectionStackView.leadingAnchor.constraint(equalTo: movesСontentView.leadingAnchor),
            movesSectionStackView.trailingAnchor.constraint(equalTo: movesСontentView.trailingAnchor)
        ])
        
        self.activityIndicator.startAnimating()
        
        Task {
            if let cachedMoves: [MoveObject] = CacheManager.shared.loadCached(key: "\(pokemonName!)_moves") {
                await MainActor.run {
                    self.dataMove = cachedMoves
                    self.activityIndicator.stopAnimating()
                    self.updateMovesUI()
                }
                return
            }
            await fetchMoves()
        }
       
    }
    
    private func createVerticalStackView() -> UIStackView {
        let stackView = UIStackView()
        stackView.axis = .vertical
        stackView.spacing = 24
        stackView.isHidden = true
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        return stackView
    }
    
    private func createHorizontalStackView() -> UIStackView {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.spacing = -110
        stackView.distribution = .fillEqually
        stackView.translatesAutoresizingMaskIntoConstraints = false
        
        return stackView
    }
    
    private func createLabel(with text: String, color: UIColor) -> UILabel {
        let label = UILabel()
        label.text = text
        label.textColor = color
        label.font = UIFont(name: "Lato-Regular", size: 11)
        
        return label
    }
    
    private func createButton(with buttonType: NavigationButton, action: Selector) -> UIButton {
        let button = UIButton()
        button.titleLabel?.font = UIFont(name: "Lato-Regular", size: 11)
        button.setTitle(buttonType.title , for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.addTarget(self, action: action, for: .touchUpInside)
        
        return button
    }
    
    private func updateSelectedButton(at index: Int) {
        navigationButtonStackView.arrangedSubviews.enumerated().forEach { (i, view) in
            guard let button = view as? UIButton else { return }
            let isSelected = (i == index)
            button.setTitleColor(isSelected ? .red : .black, for: .normal)
        }
        
        hideAllSections()
        showSection(at: index)
    }
    
    @MainActor
    private func updateMovesUI() {
        movesSectionStackView.arrangedSubviews.forEach { $0.removeFromSuperview() }
        
        for move in self.dataMove {
            let horizontalStackView = self.createHorizontalStackView()
            horizontalStackView.spacing = 8
            
            let name = self.createLabel(
                with: move.name.capitalized.replacingOccurrences(
                    of: "-",
                    with: " "
                ),
                color: .black
            )
            
            let accuracyLabel = self.createLabel(
                with: "Accuracy: \(move.accuracy ?? 0)",
                color: .black
            )
            
            let powerLabel = self.createLabel(
                with: "Power: \(String(move.power ?? 0))",
                color: .black
            )
            
            horizontalStackView.addArrangedSubview(name)
            horizontalStackView.addArrangedSubview(accuracyLabel)
            horizontalStackView.addArrangedSubview(powerLabel)
            
            self.movesSectionStackView.addArrangedSubview(horizontalStackView)
        }
        
        self.movesSectionStackView.layoutIfNeeded()
        self.scrollView.layoutIfNeeded()
    }
    
    private func hideAllSections() {
        [
            aboutSectionStackView,
            statsSectionStackView,
            evolutionSectionStackView,
            movesSectionStackView
        ].forEach { stackView in
            stackView.isHidden = true
        }
    }
    
    private func setupActivityIndicator() {
        activityIndicator.translatesAutoresizingMaskIntoConstraints = false
        activityIndicator.hidesWhenStopped = true
        activityIndicator.style = .large
        
        movesSectionStackView.addSubview(activityIndicator)
        
        NSLayoutConstraint.activate([
            activityIndicator.centerXAnchor.constraint(equalTo: movesSectionStackView.centerXAnchor),
            activityIndicator.centerYAnchor.constraint(equalTo: movesSectionStackView.topAnchor, constant: 150)
        ])
    }
    
    private func showSection(at index: Int) {
        switch index {
            
        case 0:
            aboutSectionStackView.isHidden = false
        case 1:
            statsSectionStackView.isHidden = false
        case 2:
            evolutionSectionStackView.isHidden = false
        case 3:
            movesSectionStackView.isHidden = false
        default:
            break
        }
    }
    
    private func getFormattedValueAboutSection(for section: AboutSection) -> String {
        guard let data = dataPokemon else { return "-" }
        
        let attack = data
            .moves
            .first?
            .move
            .name
            .capitalized
            .replacingOccurrences(of: "-", with: " ") ?? ""
        
        let power = data.abilities
            .map { $0.ability.name }
            .joined(separator: ", ")
            .replacingOccurrences( of: "-", with: " ")
            .capitalized
        
        guard let damage = data.stats.first(where: { $0.stat.name == "attack" })?.baseStat else {
            return ""
        }
        
        switch section {
        case .height:
            return "\(data.height) mm"
        case .weight:
            return "\(data.weight ?? 0) kg"
        case .power:
            return power
        case .attack:
            return attack
        case .damage:
            return String(damage)
        }
    }
    
    @MainActor
    private func fetchMoves() async {
        let pokeApiConnector = PokeApiConnector()
        
        do {
            var moves: [MoveObject] = []
            
            let totalMoves = dataPokemon?.moves.count ?? 0
            var loadedMoves = 0
            
            for move in dataPokemon?.moves ?? [] {
                let moveData = try await pokeApiConnector.getMove(for: move.move.url)
                moves.append(moveData)
                loadedMoves += 1
            }
            
            self.activityIndicator.stopAnimating()
            self.dataMove = moves
            self.updateMovesUI()
            
        } catch {
            self.activityIndicator.stopAnimating()
            print(error.localizedDescription)
        }
    }
    
}

enum NavigationButton {
    case about
    case stats
    case evolutions
    case moves
    
    var title: String {
        switch self {
        case .about: "About"
        case .stats: "Stats"
        case .evolutions: "Evolutions"
        case .moves: "Moves"
        }
    }
}

enum AboutSection {
    case height
    case weight
    case power
    case attack
    case damage
    
    var title: String {
        switch self {
        case .height: "Height"
        case .weight: "Weight"
        case .power: "Power"
        case .attack: "Attack"
        case .damage: "Damage"
        }
    }
    
}

@available(iOS 17.0, *)
#Preview {
    let pokemonVC = PokemonDetailViewController()
    pokemonVC.dataPokemon = PokemonDetailObject(
        abilities: [
            Ability(ability: AbilityDetail(name: "blaze")),
            Ability(ability: AbilityDetail(name: "solar-power"))
        ],
        height: 6,
        id: 4,
        moves: [
            MoveWrapper(move: Move(name: "mega-punch", url: "https://pokeapi.co/api/v2/move/5")),
            MoveWrapper(move: Move(name: "fire-punch", url: "https://pokeapi.co/api/v2/move/9"))
        ],
        sprites: Sprites(
            other: OtherSprites(
                home: Home(frontDefault: "https://raw.githubusercontent.com/PokeAPI/sprites/master/sprites/pokemon/other/home/4.png")
            )
        ),
        stats:
            [
                StatObject(baseStat: 81, stat: Stat(name: "speed")),
                StatObject(baseStat: 12, stat: Stat(name: "attack")),
                StatObject(baseStat: 81, stat: Stat(name: "speed")),
                StatObject(baseStat: 12, stat: Stat(name: "attack")),
                StatObject(baseStat: 81, stat: Stat(name: "speed")),
                StatObject(baseStat: 12, stat: Stat(name: "attack")),
                StatObject(baseStat: 81, stat: Stat(name: "speed")),
                StatObject(baseStat: 12, stat: Stat(name: "attack")),
                StatObject(baseStat: 81, stat: Stat(name: "speed")),
                StatObject(baseStat: 12, stat: Stat(name: "attack")),
                StatObject(baseStat: 81, stat: Stat(name: "speed")),
                StatObject(baseStat: 12, stat: Stat(name: "attack")),
                StatObject(baseStat: 81, stat: Stat(name: "speed")),
                StatObject(baseStat: 12, stat: Stat(name: "attack")),
            ],
        weight: 85
    )
    pokemonVC.pokemonName = "Pikachu"
    pokemonVC.pokemonImage = UIImage(named: "photo.stack") ?? UIImage(systemName: "questionmark")
    
    return pokemonVC
}
