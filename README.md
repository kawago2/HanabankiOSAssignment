# HanabankiOSAssignment

A simple UIKit app that searches Pokémon TCG cards from the public Pokémon TCG API and displays results in a paginated collection view.

## Setup

1. Install CocoaPods if needed.
2. Run `pod install` from the repository root.
3. Open `HanabankiOSAssignment.xcworkspace`.
4. Build and run the app on a simulator or device.

## API

This app uses the TCGdex API:

- Base endpoint: `https://api.tcgdex.net/v2/en/cards`
- Pagination: `pagination:page` and `pagination:itemsPerPage`
- Search query params: `name`, `types`, `evolveFrom`

Supported search fields:

- Name
- Types
- evolvesFrom

The app loads 8 cards per request and automatically fetches the next page when the user reaches the end of the list.

## Architecture

The code follows a lightweight MVVM structure:

- `ViewController` owns the UIKit screens and user interaction.
- `PokemonListViewModel` handles paging, search state, and error state.
- `PokemonAPIService` performs networking with `URLSession`.
- `PokemonCard` and related DTOs model the API response.

## Notes

- SnapKit is used for layout.
- Detail screens are pushed through `UINavigationController`.
- Network errors, empty results, and offline states are surfaced in the UI.