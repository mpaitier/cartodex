import 'package:cartodex/core/constants/card_rarities.dart';
import 'package:cartodex/domain/entities/account.dart';
import 'package:cartodex/domain/entities/card_category.dart';
import 'package:cartodex/domain/entities/card_kind.dart';
import 'package:cartodex/domain/entities/pack_point_cost_line.dart';
import 'package:cartodex/domain/entities/pokemon_card.dart';
import 'package:cartodex/presentation/set_detail/bloc/owner_cards_scope.dart';
import 'package:cartodex/presentation/set_detail/bloc/ownership_filter.dart';
import 'package:cartodex/presentation/set_detail/bloc/set_detail_state.dart';
import 'package:cartodex/presentation/set_detail/bloc/sharing_filter.dart';
import 'package:flutter_test/flutter_test.dart';

PokemonCard _pokemon(String number, String element) => PokemonCard(
      id: 'A1-$number',
      localId: number,
      name: 'Carte $number',
      category: CardCategory.pokemon,
      setId: 'A1',
      setName: 'Genetic Apex',
      rarity: 'C',
      types: [element],
    );

PokemonCard _trainer(String number, CardCategory category) => PokemonCard(
      id: 'A1-$number',
      localId: number,
      name: 'Carte $number',
      category: category,
      setId: 'A1',
      setName: 'Genetic Apex',
      rarity: 'C',
    );

List<String> _ids(List<PokemonCard> cards) => [for (final c in cards) c.id];

void main() {
  final cards = [
    _trainer('1', CardCategory.item),
    _pokemon('2', 'fire'),
    _pokemon('3', 'grass'),
    _trainer('4', CardCategory.supporter),
    _pokemon('5', 'grass'),
  ];

  group('SetDetailState.availableKinds', () {
    test('liste les éléments puis les types de Dresseur présents', () {
      final state = SetDetailState(cards: cards);
      expect(state.availableKinds, [
        CardKind.grass,
        CardKind.fire,
        CardKind.supporter,
        CardKind.item,
      ]);
    });
  });

  group('SetDetailState.visibleCards et le filtre par type', () {
    test('sans type coché, toutes les cartes restent visibles', () {
      final state = SetDetailState(cards: cards);
      expect(_ids(state.visibleCards), ['A1-1', 'A1-2', 'A1-3', 'A1-4', 'A1-5']);
    });

    test('ne garde que les éléments cochés', () {
      final state = SetDetailState(
        cards: cards,
        selectedKinds: const {CardKind.grass},
      );
      expect(_ids(state.visibleCards), ['A1-3', 'A1-5']);
    });

    test('mélange éléments et types de Dresseur', () {
      final state = SetDetailState(
        cards: cards,
        selectedKinds: const {CardKind.fire, CardKind.supporter},
      );
      expect(_ids(state.visibleCards), ['A1-2', 'A1-4']);
    });
  });

  group('SetDetailState.activeFilterCount', () {
    test('vaut 0 sans aucun filtre', () {
      expect(SetDetailState(cards: cards).activeFilterCount, 0);
    });

    test('compte un par filtre actif, quel que soit le nombre de puces', () {
      final state = SetDetailState(
        cards: cards,
        selectedPack: 'Mewtwo',
        selectedKinds: const {CardKind.grass, CardKind.item},
        ownershipFilter: OwnershipFilter.notOwned,
      );
      expect(state.activeFilterCount, 3);
    });
  });

  group('SetDetailState : compteurs de progression filtrés', () {
    final progressCards = [
      _pokemon('1', 'grass'),
      _pokemon('2', 'grass'),
      _pokemon('3', 'fire'),
      _trainer('4', CardCategory.item),
    ];
    // Toutes les cartes de test sont de rareté "C" : collection de base.
    const ownedByPrimary = {'1', '3'};

    SetDetailState stateWith({
      Set<CardKind> kinds = const {},
      OwnershipFilter ownership = OwnershipFilter.all,
    }) {
      return SetDetailState(
        cards: progressCards,
        accounts: [
          Account(
            id: 'main',
            name: 'Principal',
            gameAccountId: '0000',
            isPrimary: true,
            createdAt: DateTime(2026),
          ),
        ],
        ownershipByAccountId: {
          'main': {for (final n in ownedByPrimary) 'A1-$n'},
        },
        selectedKinds: kinds,
        ownershipFilter: ownership,
      );
    }

    test('sans filtre, portent sur tout le set', () {
      final state = stateWith();
      expect(state.baseTotal, 4);
      expect(state.baseOwned, 2);
      expect(state.hasContentFilters, isFalse);
    });

    test('suivent le filtre par type', () {
      final state = stateWith(kinds: const {CardKind.grass});
      expect(state.baseTotal, 2);
      expect(state.baseOwned, 1);
      expect(state.hasContentFilters, isTrue);
    });

    test('ignorent le filtre de possession', () {
      final state = stateWith(ownership: OwnershipFilter.notOwned);
      expect(state.baseTotal, 4);
      expect(state.baseOwned, 2);
      expect(state.hasContentFilters, isFalse);
    });
  });

  group('SetDetailState : cartes uniques', () {
    // A1 : le principal a 1, alice a 2 et 3, bob a 3 et 4.
    // Seule la carte 2 est unique à alice, seule la 4 l'est à bob.
    final uniqueCards = [
      _pokemon('1', 'grass'),
      _pokemon('2', 'grass'),
      _pokemon('3', 'fire'),
      _pokemon('4', 'fire'),
      _pokemon('5', 'fire'),
    ];

    Account account(String id, {bool isPrimary = false}) => Account(
          id: id,
          name: id,
          gameAccountId: '0000',
          isPrimary: isPrimary,
          createdAt: DateTime(2026),
        );

    SetDetailState stateWith({
      OwnershipFilter ownership = OwnershipFilter.secondary,
      String? secondaryAccountId,
      String? ownerAccountId,
      OwnerCardsScope scope = OwnerCardsScope.extras,
      SharingFilter sharing = SharingFilter.all,
      Set<CardKind> kinds = const {},
    }) {
      return SetDetailState(
        cards: uniqueCards,
        accounts: [
          account('main', isPrimary: true),
          account('alice'),
          account('bob'),
        ],
        ownershipByAccountId: const {
          'main': {'A1-1'},
          'alice': {'A1-2', 'A1-3'},
          'bob': {'A1-3', 'A1-4'},
        },
        ownershipFilter: ownership,
        secondaryFilterAccountId: secondaryAccountId,
        ownerFilterAccountId: ownerAccountId,
        ownerCardsScope: scope,
        sharingFilter: sharing,
        selectedKinds: kinds,
      );
    }

    test("n'est pas proposé sans compte secondaire précis", () {
      final state = stateWith(sharing: SharingFilter.unique);
      expect(state.isSharingFilterAvailable, isFalse);
      expect(state.effectiveSharingFilter, SharingFilter.all);
      expect(_ids(state.visibleCards), ['A1-2', 'A1-3', 'A1-4']);
    });

    test('compte les cartes uniques du compte choisi', () {
      expect(stateWith(secondaryAccountId: 'alice').uniqueCardCount, 1);
      expect(stateWith(secondaryAccountId: 'bob').uniqueCardCount, 1);
    });

    test('ne garde que les cartes que ce compte est seul à avoir', () {
      final alice = stateWith(secondaryAccountId: 'alice', sharing: SharingFilter.unique);
      expect(_ids(alice.visibleCards), ['A1-2']);
      final bob = stateWith(secondaryAccountId: 'bob', sharing: SharingFilter.unique);
      expect(_ids(bob.visibleCards), ['A1-4']);
    });

    test("s'applique aussi à un écran restreint à un compte", () {
      final state = stateWith(
        ownership: OwnershipFilter.all,
        ownerAccountId: 'bob',
        sharing: SharingFilter.unique,
      );
      expect(state.isSharingFilterAvailable, isTrue);
      expect(_ids(state.visibleCards), ['A1-4']);
      expect(state.activeFilterCount, 1);
    });

    test('le compteur suit le filtre par type', () {
      final state = stateWith(
        secondaryAccountId: 'alice',
        kinds: const {CardKind.fire},
      );
      expect(state.uniqueCardCount, 0);
    });

    test('compte avec la possession dans les filtres actifs', () {
      final state = stateWith(secondaryAccountId: 'alice', sharing: SharingFilter.unique);
      expect(state.activeFilterCount, 1);
    });
  });
  group('SetDetailState : partage et portée d\'un compte', () {
    final sharingCards = [
      _pokemon('1', 'grass'),
      _pokemon('2', 'grass'),
      _pokemon('3', 'fire'),
      _pokemon('4', 'fire'),
      _pokemon('5', 'fire'),
    ];

    Account account(String id, {bool isPrimary = false}) => Account(
          id: id,
          name: id,
          gameAccountId: '0000',
          isPrimary: isPrimary,
          createdAt: DateTime(2026),
        );

    // bob possède 1 (aussi au principal), 3 (aussi chez alice), 4 (seul)
    // et 5 (aussi au principal et chez alice).
    SetDetailState ownerState({
      String ownerAccountId = 'bob',
      OwnerCardsScope scope = OwnerCardsScope.extras,
      SharingFilter sharing = SharingFilter.all,
      OwnershipFilter ownership = OwnershipFilter.all,
      String? secondaryAccountId,
    }) {
      return SetDetailState(
        cards: sharingCards,
        accounts: [
          account('main', isPrimary: true),
          account('alice'),
          account('bob'),
        ],
        ownershipByAccountId: const {
          'main': {'A1-1', 'A1-5'},
          'alice': {'A1-2', 'A1-3', 'A1-5'},
          'bob': {'A1-1', 'A1-3', 'A1-4', 'A1-5'},
        },
        ownershipFilter: ownership,
        secondaryFilterAccountId: secondaryAccountId,
        ownerFilterAccountId: ownerAccountId,
        ownerCardsScope: scope,
        sharingFilter: sharing,
      );
    }

    test('par défaut, seulement les cartes absentes du principal', () {
      final state = ownerState();
      expect(_ids(state.visibleCards), ['A1-3', 'A1-4']);
      expect(state.activeFilterCount, 0);
    });

    test('« Toutes ses cartes » montre aussi celles du principal', () {
      final state = ownerState(scope: OwnerCardsScope.all);
      expect(_ids(state.visibleCards), ['A1-1', 'A1-3', 'A1-4', 'A1-5']);
      expect(state.activeFilterCount, 1);
    });

    test('la portée ne s\'applique pas au compte principal', () {
      final state = ownerState(ownerAccountId: 'main');
      expect(state.isOwnerCardsScopeAvailable, isFalse);
      expect(_ids(state.visibleCards), ['A1-1', 'A1-5']);
    });

    test('partagées, en plus du principal', () {
      final state = ownerState(sharing: SharingFilter.shared);
      expect(_ids(state.visibleCards), ['A1-3']);
    });

    test('partagées, toutes ses cartes', () {
      final state = ownerState(
        scope: OwnerCardsScope.all,
        sharing: SharingFilter.shared,
      );
      expect(_ids(state.visibleCards), ['A1-1', 'A1-3', 'A1-5']);
    });

    test('uniques, quelle que soit la portée', () {
      for (final scope in OwnerCardsScope.values) {
        final state = ownerState(scope: scope, sharing: SharingFilter.unique);
        expect(_ids(state.visibleCards), ['A1-4']);
      }
    });

    test('les compteurs suivent la portée', () {
      final extras = ownerState();
      expect(extras.uniqueCardCount, 1);
      expect(extras.sharedCardCount, 1);
      final all = ownerState(scope: OwnerCardsScope.all);
      expect(all.uniqueCardCount, 1);
      expect(all.sharedCardCount, 3);
    });

    test('partagées dans le sous-filtre des secondaires', () {
      final state = ownerState(
        ownerAccountId: 'unused',
        ownership: OwnershipFilter.secondary,
        secondaryAccountId: 'alice',
        sharing: SharingFilter.shared,
      ).copyWith(ownerFilterAccountId: null);
      // alice sans le principal : 2 (seule) et 3 (aussi chez bob).
      expect(_ids(state.visibleCards), ['A1-3']);
      expect(state.sharedCardCount, 1);
      expect(state.uniqueCardCount, 1);
    });
  });

  group('SetDetailState.missingPackPointCostForGroup', () {
    PokemonCard card(String number, String rarity) => PokemonCard(
          id: 'A1-$number',
          localId: number,
          name: 'Carte $number',
          category: CardCategory.pokemon,
          setId: 'A1',
          setName: 'Genetic Apex',
          rarity: rarity,
          types: const ['grass'],
          packs: const ['Mewtwo'],
        );

    final shopCards = [
      card('1', 'C'), // principal
      card('2', 'U'), // secondaire seulement
      card('3', 'R'), // manquante : 150
      card('4', 'AR'), // manquante : 400
      card('5', 'UR'), // manquante : 2500
    ];

    SetDetailState stateWith({
      Set<CardRarity> rarities = const {},
      OwnershipFilter ownership = OwnershipFilter.all,
    }) {
      return SetDetailState(
        cards: shopCards,
        accounts: [
          Account(
            id: 'main',
            name: 'Principal',
            gameAccountId: '0000',
            isPrimary: true,
            createdAt: DateTime(2026),
          ),
          Account(
            id: 'alt',
            name: 'Secondaire',
            gameAccountId: '0001',
            isPrimary: false,
            createdAt: DateTime(2026),
          ),
        ],
        ownershipByAccountId: const {
          'main': {'A1-1'},
          'alt': {'A1-2'},
        },
        selectedRarities: rarities,
        ownershipFilter: ownership,
      );
    }

    test('ne compte que les cartes que personne ne possède', () {
      final cost = stateWith().missingPackPointCostForGroup(
        CardGroupFilter.all,
      );
      expect(cost.points, 3050);
      expect(cost.cardCount, 3);
    });

    test('suit le volet affiché', () {
      final state = stateWith();
      final diamond =
          state.missingPackPointCostForGroup(CardGroupFilter.diamond);
      expect(diamond.points, 150);
      expect(diamond.cardCount, 1);
      final nonDiamond =
          state.missingPackPointCostForGroup(CardGroupFilter.nonDiamond);
      expect(nonDiamond.points, 2900);
      expect(nonDiamond.cardCount, 2);
    });

    test('suit le filtre de rareté', () {
      final state = stateWith(
        rarities: {const CardRarity(RarityGroup.crown, 1)},
      );
      expect(
        state.missingPackPointCostForGroup(CardGroupFilter.all).lines,
        [
          const PackPointCostLine(
            rarity: CardRarity(RarityGroup.crown, 1),
            unitPrice: 2500,
            count: 1,
          ),
        ],
      );
    });

    test('ignore le filtre de possession', () {
      final state = stateWith(ownership: OwnershipFilter.primary);
      expect(
        state.missingPackPointCostForGroup(CardGroupFilter.all).points,
        3050,
      );
    });
  });
}
