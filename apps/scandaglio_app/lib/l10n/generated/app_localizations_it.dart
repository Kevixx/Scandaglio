// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get appTitle => 'Scandaglio';

  @override
  String get workspaceDefaultName => 'La mia cucina';

  @override
  String get navRecipes => 'Ricette';

  @override
  String get navPurchases => 'Acquisti';

  @override
  String get navIngredients => 'Ingredienti';

  @override
  String get navGuide => 'Come funziona';

  @override
  String get navSettings => 'Impostazioni';

  @override
  String get navSectionCore => 'Food cost';

  @override
  String get navSectionOptional => 'Opzionale · Dispensa e scorte';

  @override
  String get commonSave => 'Salva';

  @override
  String get commonCancel => 'Annulla';

  @override
  String get commonOk => 'OK';

  @override
  String get commonEdit => 'Modifica';

  @override
  String get commonDelete => 'Elimina';

  @override
  String get commonAdd => 'Aggiungi';

  @override
  String get commonRemove => 'Rimuovi';

  @override
  String get commonApply => 'Applica';

  @override
  String get commonLoading => 'Caricamento…';

  @override
  String get commonErrorGeneric => 'Qualcosa è andato storto. Riprova.';

  @override
  String get commonLoadSample => 'Carica esempio Carbonara';

  @override
  String get commonSampleLoaded => 'Dati di esempio caricati.';

  @override
  String commonDeleteConfirmTitle(String itemName) {
    return 'Eliminare $itemName?';
  }

  @override
  String get commonDeleteConfirmBody =>
      'L\'elemento verrà rimosso dai tuoi elenchi.';

  @override
  String get commonNoPrice => 'Senza prezzo';

  @override
  String get commonLearnHow => 'Come funziona';

  @override
  String commonPortionsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count porzioni',
      one: '1 porzione',
    );
    return '$_temp0';
  }

  @override
  String commonPortionsDecimal(String amount) {
    return '$amount porzioni';
  }

  @override
  String get dimensionMass => 'Peso (g / kg)';

  @override
  String get dimensionVolume => 'Volume (ml / l)';

  @override
  String get dimensionCount => 'Pezzi (pz / dozzina)';

  @override
  String get unitGram => 'g';

  @override
  String get unitKilogram => 'kg';

  @override
  String get unitMillilitre => 'ml';

  @override
  String get unitCentilitre => 'cl';

  @override
  String get unitDecilitre => 'dl';

  @override
  String get unitLitre => 'l';

  @override
  String get unitPiece => 'pz';

  @override
  String get unitDozen => 'doz';

  @override
  String get costingMethodLastPrice => 'Ultimo prezzo pagato';

  @override
  String get costingMethodWeightedAverage => 'Media ponderata';

  @override
  String get validationNameRequired => 'Inserisci un nome.';

  @override
  String get validationYieldOutOfRange =>
      'La resa deve essere maggiore di 0% e al massimo 100%.';

  @override
  String get validationPortionsTooSmall =>
      'Le porzioni devono essere almeno 1.';

  @override
  String get validationLinesRequired => 'Aggiungi almeno una riga.';

  @override
  String get validationQuantityNotPositive =>
      'Le quantità devono essere maggiori di zero.';

  @override
  String get validationPriceNegative => 'I prezzi non possono essere negativi.';

  @override
  String get validationUnknownIngredient =>
      'Seleziona un ingrediente per ogni riga.';

  @override
  String get validationUnitDimensionMismatch =>
      'L\'unità scelta non corrisponde al tipo di misura dell\'ingrediente (imposta densità o peso/pezzo per convertire).';

  @override
  String get validationConversionFactorNotPositive =>
      'La densità e il peso per pezzo devono essere maggiori di zero.';

  @override
  String get validationPercentageOutOfRange =>
      'La percentuale è fuori dall\'intervallo consentito.';

  @override
  String get validationCurrencyMismatch =>
      'La valuta non corrisponde a quella dell\'area di lavoro.';

  @override
  String get validationCurrencyInvalid =>
      'Inserisci un codice valuta ISO di 3 lettere (es. EUR).';

  @override
  String get validationInvalidNumber => 'Inserisci un numero valido.';

  @override
  String get validationNotFound => 'Elemento non trovato.';

  @override
  String validationIngredientInUseRecipes(String recipes) {
    return 'Impossibile eliminare: ancora usato nelle ricette ($recipes). Rimuovilo prima da lì.';
  }

  @override
  String validationIngredientInUsePurchases(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Impossibile eliminare: ancora presente in $count acquisti. Rimuovilo prima da lì.',
      one:
          'Impossibile eliminare: ancora presente in 1 acquisto. Rimuovilo prima da lì.',
    );
    return '$_temp0';
  }

  @override
  String validationIngredientInUseBoth(String recipes, int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'Impossibile eliminare: ancora usato nelle ricette ($recipes) e in $count acquisti. Rimuovilo prima da lì.',
      one:
          'Impossibile eliminare: ancora usato nelle ricette ($recipes) e in 1 acquisto. Rimuovilo prima da lì.',
    );
    return '$_temp0';
  }

  @override
  String get ingredientsTitle => 'Ingredienti';

  @override
  String get ingredientsHintBanner =>
      'Catalogo dispensa opzionale: gli ingredienti si creano automaticamente anche quando salvi una ricetta. Imposta qui un prezzo diretto, oppure registra le spese in Acquisti per tracciare le scorte.';

  @override
  String get ingredientsAddButton => 'Nuovo ingrediente';

  @override
  String get ingredientsEmptyTitle => 'Nessun ingrediente';

  @override
  String get ingredientsEmptyBody =>
      'Gli ingredienti sono i prodotti con cui cucini (senza prezzo qui). Aggiungili con la loro resa utile % dopo lo scarto, poi registra spese e prezzi nella sezione Acquisti.';

  @override
  String get ingredientsFormNewTitle => 'Nuovo ingrediente';

  @override
  String get ingredientsFormEditTitle => 'Modifica ingrediente';

  @override
  String get ingredientsNameLabel => 'Nome ingrediente';

  @override
  String get ingredientsCategoryLabel => 'Categoria (opzionale)';

  @override
  String get ingredientsDimensionLabel => 'Unità di misura';

  @override
  String get ingredientsYieldLabel => 'Resa utile (%)';

  @override
  String ingredientsYieldAmountLabel(String unit) {
    return 'Quantità utile ($unit)';
  }

  @override
  String ingredientsYieldAmountHelper(
    String usable,
    String total,
    String percent,
  ) {
    return '$usable utili su $total (= $percent)';
  }

  @override
  String ingredientsYieldAmountRangeHelper(String total) {
    return 'Inserisci una quantità utile fino a $total.';
  }

  @override
  String ingredientsYieldAmountExceedsError(String total) {
    return 'La quantità utile deve essere maggiore di 0 e al massimo $total.';
  }

  @override
  String ingredientsDirectPriceLabel(String currency) {
    return 'Prezzo ($currency, opzionale)';
  }

  @override
  String get ingredientsAdvancedToggle =>
      'Opzioni avanzate (scarto %, categoria, conversioni)';

  @override
  String get ingredientsConversionsHeading => 'Conversioni unità (opzionali)';

  @override
  String get ingredientsDensityLabel => 'Densità (g/ml)';

  @override
  String get ingredientsDensityHelper =>
      'Permette di usare sia g/kg sia ml/l (es. olio d\'oliva 0,91).';

  @override
  String get ingredientsGramsPerPieceLabel => 'Peso per pezzo (g/pz)';

  @override
  String get ingredientsGramsPerPieceHelper =>
      'Permette di usare sia pz/doz sia g/kg (es. uovo 60).';

  @override
  String ingredientsDensityBadge(String value) {
    return '$value g/ml';
  }

  @override
  String ingredientsPieceWeightBadge(String value) {
    return '$value g/pz';
  }

  @override
  String ingredientsSuppliersLabel(String suppliers) {
    return 'Acquistato da: $suppliers';
  }

  @override
  String get ingredientsSearchHint => 'Cerca per nome, categoria o fornitore…';

  @override
  String get ingredientsSearchClearTooltip => 'Cancella ricerca';

  @override
  String get ingredientsFilterCategoryLabel => 'Categoria';

  @override
  String get ingredientsFilterAllCategories => 'Tutte le categorie';

  @override
  String get ingredientsFilterSupplierLabel => 'Fornitore';

  @override
  String get ingredientsFilterAllSuppliers => 'Tutti i fornitori';

  @override
  String get ingredientsFilterClearAll => 'Azzera filtri';

  @override
  String ingredientsFilterResultsCount(int shown, int total) {
    String _temp0 = intl.Intl.pluralLogic(
      shown,
      locale: localeName,
      other: '$shown di $total ingredienti',
      one: '1 di $total ingredienti',
    );
    return '$_temp0';
  }

  @override
  String get ingredientsFilterEmptyTitle => 'Nessun ingrediente trovato';

  @override
  String get ingredientsFilterEmptyBody =>
      'Prova a modificare la ricerca o i filtri per categoria e fornitore.';

  @override
  String ingredientsYieldBadge(String percent) {
    return 'Resa $percent';
  }

  @override
  String ingredientsStockLabel(String quantity) {
    return 'Scorta utile: $quantity';
  }

  @override
  String ingredientsEpCostLabel(String price, String unit) {
    return 'Costo utile: $price/$unit';
  }

  @override
  String ingredientsPaidToUsableCostLabel(
    String paid,
    String usable,
    String unit,
    String yield,
  ) {
    return 'Pagato $paid/$unit → Utile $usable/$unit (÷ $yield)';
  }

  @override
  String get purchasesTitle => 'Spesa e acquisti';

  @override
  String get purchasesHintBanner =>
      'Qui vivono prezzi e scorte. Inserisci cosa hai comprato e quanto hai pagato: Scandaglio calcola il costo unitario di ogni ingrediente e aggiorna quanti piatti puoi preparare.';

  @override
  String get purchasesAddButton => 'Nuovo acquisto';

  @override
  String get purchasesEmptyTitle => 'Nessun acquisto registrato';

  @override
  String get purchasesEmptyBody =>
      'Inserisci scontrini o fatture dei fornitori con confezioni e prezzi. Le ricette useranno automaticamente questi costi e queste quantità.';

  @override
  String get purchasesFormNewTitle => 'Nuova lista acquisti';

  @override
  String get purchasesFormEditTitle => 'Modifica lista acquisti';

  @override
  String get purchasesSupplierLabel => 'Fornitore / negozio (opzionale)';

  @override
  String get purchasesDateLabel => 'Data acquisto';

  @override
  String get purchasesNoteLabel => 'Note (opzionale)';

  @override
  String get purchasesLinesHeading => 'Articoli acquistati';

  @override
  String get purchasesAddLine => 'Aggiungi articolo';

  @override
  String get purchasesNewIngredientInline => 'Crea ingrediente';

  @override
  String get purchasesIngredientLabel => 'Ingrediente';

  @override
  String get purchasesPackCountLabel => 'Confezioni (n.)';

  @override
  String purchasesPackSizeLabel(String unit) {
    return 'Formato ($unit)';
  }

  @override
  String get purchasesUnitLabel => 'Unità';

  @override
  String purchasesTotalPriceLabel(String currency) {
    return 'Totale riga ($currency)';
  }

  @override
  String purchasesUnitCostPreview(String price, String unit) {
    return '$price/$unit pagato';
  }

  @override
  String get purchasesDefaultSupplier => 'Spesa';

  @override
  String purchasesLineCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count articoli',
      one: '1 articolo',
    );
    return '$_temp0';
  }

  @override
  String get purchasesTotalLabel => 'Totale';

  @override
  String get recipesTitle => 'Ricette e food cost';

  @override
  String get recipesHintBanner =>
      'Calcola il food cost direttamente qui: crea un piatto, inserisci ingredienti e prezzi e ottieni subito costo a piatto, food cost % e prezzo di menu consigliato. Acquisti e scorte sono opzionali.';

  @override
  String get recipesAddButton => 'Nuova ricetta';

  @override
  String get recipesEmptyTitle => 'Nessuna ricetta';

  @override
  String get recipesEmptyBody =>
      'Crea una ricetta per 1 porzione o più porzioni per vedere il food cost esatto a piatto, il prezzo consigliato, il guadagno a piatto e quante porzioni puoi fare con la spesa.';

  @override
  String get recipesFormNewTitle => 'Nuova ricetta';

  @override
  String get recipesFormEditTitle => 'Modifica ricetta';

  @override
  String get recipesNameLabel => 'Nome ricetta';

  @override
  String get recipesPortionsLabel => 'Porzioni prodotte';

  @override
  String recipesQFactorLabel(String defaultPercent) {
    return 'Fattore Q % (vuoto = predefinito $defaultPercent)';
  }

  @override
  String recipesMenuPriceLabel(String currency) {
    return 'Prezzo di menu IVA incl. ($currency, opzionale)';
  }

  @override
  String get recipesNotesLabel => 'Note (opzionale)';

  @override
  String get recipesLinesHeading => 'Ingredienti (quantità utili / pulite)';

  @override
  String get recipesAddLine => 'Aggiungi ingrediente';

  @override
  String get recipesQuantityLabel => 'Quantità';

  @override
  String get recipesIngredientNameLabel =>
      'Ingrediente (scegli o scrivi nuovo)';

  @override
  String recipesUnitPriceLabel(String currency) {
    return 'Prezzo ($currency)';
  }

  @override
  String get recipesPriceForLabel => 'Per';

  @override
  String get recipesLiveSummaryTitle => 'Anteprima food cost';

  @override
  String recipesSuggestedMenuLabel(String target) {
    return 'Menu consigliato ($target)';
  }

  @override
  String get recipesMoreOptionsLabel => 'Altre opzioni (fattore Q %, note)';

  @override
  String get recipesAutoCreateHint =>
      'Scrivi qualsiasi ingrediente e il suo prezzo: i nuovi ingredienti vengono salvati automaticamente in dispensa.';

  @override
  String get recipesCardCostPerPlate => 'Costo / piatto';

  @override
  String get recipesCardMenuPrice => 'Prezzo menu';

  @override
  String get recipesCardFoodCost => 'Food cost';

  @override
  String get recipesCardProfit => 'Guadagno / piatto';

  @override
  String get recipesCardMaxPortions => 'Scorte per';

  @override
  String get recipesUnpricedWarning =>
      'Alcuni ingredienti non hanno ancora un acquisto: aggiungili in Acquisti per completare il costo del piatto.';

  @override
  String get recipesDetailNotFound => 'Ricetta non trovata.';

  @override
  String get recipesTabCosting => 'Costo e dosi';

  @override
  String get recipesTabPricing => 'Prezzo e guadagno';

  @override
  String get recipesTabProduction => 'Scorte e avanzi';

  @override
  String get costingScaleHeading => 'Ricalcola dosi';

  @override
  String get costingScalePortionsLabel => 'Porzioni desiderate';

  @override
  String costingBaseYieldLabel(String portions) {
    return 'Ricetta base: $portions';
  }

  @override
  String get costingSubtotalLabel => 'Subtotale ingredienti';

  @override
  String costingQFactorTileLabel(String percent) {
    return 'Fattore Q ($percent)';
  }

  @override
  String costingQFactorRowLabel(String percent) {
    return 'Fattore Q ($percent — sale, olio, spezie)';
  }

  @override
  String costingBatchTotalLabel(String portions) {
    return 'Totale per $portions';
  }

  @override
  String get costingTopDriverBadge => 'Costo principale';

  @override
  String get costingEditLineTitle => 'Modifica ingrediente e prezzo';

  @override
  String costingEditLineTooltip(String name) {
    return 'Modifica $name';
  }

  @override
  String get costingEditLinePurchasePriceNote =>
      'Modificando il prezzo aggiorni anche l\'ultimo acquisto di questo ingrediente (le scorte restano invariate).';

  @override
  String costingEditLineBaseYieldHint(String portions) {
    return 'La dose si riferisce alla ricetta base ($portions).';
  }

  @override
  String get recipesRenameTooltip => 'Rinomina ricetta';

  @override
  String get costingEditQFactorTooltip =>
      'Modifica fattore Q per questa ricetta';

  @override
  String costingQFactorSubtitle(String defaultPercent) {
    return 'Sovrascrivi il valore predefinito ($defaultPercent) per questa ricetta, oppure lascia vuoto per usare il predefinito.';
  }

  @override
  String get costingEditBasePortionsTooltip => 'Modifica porzioni base';

  @override
  String get costingNotesHeading => 'Note';

  @override
  String get costingNotesEmptyHint =>
      'Aggiungi note di cucina (preparazione, impiattamento, promemoria…)';

  @override
  String costingShareLabel(String percent) {
    return '$percent del costo';
  }

  @override
  String costingLineFormula(String qty, String price, String unit) {
    return '$qty × $price/$unit utile';
  }

  @override
  String costingLineConvertedFormula(
    String qty,
    String converted,
    String price,
    String unit,
  ) {
    return '$qty (= $converted) × $price/$unit utile';
  }

  @override
  String get formulaBlockLabel => 'Formula';

  @override
  String get guideExampleLabel => 'Esempio';

  @override
  String costingFormulaSummary(
    String subtotal,
    String qFactorPercent,
    String qFactorAmount,
    String portions,
    String perPortion,
  ) {
    return 'Totale lotto   = $subtotal + $qFactorPercent fattore Q ($qFactorAmount)\nCosto / piatto = Totale lotto ÷ $portions = **$perPortion**';
  }

  @override
  String get pricingSuggesterTitle => 'Suggerisci prezzo di menu';

  @override
  String pricingRecipeTargetReset(String defaultPercent) {
    return 'Usa predefinito ($defaultPercent)';
  }

  @override
  String get pricingModeAddPercent => 'Aggiungi % sul costo';

  @override
  String get pricingModeFoodCost => 'Obiettivo food cost %';

  @override
  String get pricingAddPercentInputLabel => '% aggiunta sul costo (es. 200)';

  @override
  String get pricingFoodCostInputLabel =>
      'Food cost obiettivo sul prezzo netto (es. 28)';

  @override
  String get pricingSuggestedNet => 'Prezzo netto (IVA escl.)';

  @override
  String pricingSuggestedGross(String vat) {
    return 'Prezzo menu (IVA $vat incl.)';
  }

  @override
  String pricingFormulaAddPercent(
    String cost,
    String percent,
    String net,
    String vat,
    String gross,
  ) {
    return 'Prezzo netto = $cost × (1 + $percent) = **$net**\nPrezzo menu  = $net × (1 + $vat IVA) = **$gross**';
  }

  @override
  String pricingFormulaFoodCost(
    String cost,
    String percent,
    String net,
    String vat,
    String gross,
  ) {
    return 'Prezzo netto = $cost ÷ $percent = **$net**\nPrezzo menu  = $net × (1 + $vat IVA) = **$gross**';
  }

  @override
  String get pricingUseAsMenuPrice => 'Usa come prezzo di menu';

  @override
  String get pricingAnalyzerTitle => 'Analizza il tuo prezzo di menu';

  @override
  String get pricingCalculatorTitle => 'Prezzo di menu e food cost';

  @override
  String get pricingCalculatorSubtitle =>
      'Modifica il prezzo di menu oppure il food cost %: l\'altro si aggiorna in tempo reale.';

  @override
  String get pricingFoodCostFieldLabel => 'Food cost (%)';

  @override
  String get pricingLinkedTooltip =>
      'Prezzo di menu e food cost % si aggiornano insieme';

  @override
  String pricingMenuPriceInputLabel(Object currency) {
    return 'Prezzo di menu IVA incl. ($currency)';
  }

  @override
  String get pricingSaveMenuPrice => 'Salva prezzo';

  @override
  String get pricingMenuPriceSaved => 'Prezzo di menu aggiornato.';

  @override
  String get pricingNetPriceLabel => 'Ricavo netto (IVA escl.)';

  @override
  String pricingVatAmountLabel(String percent) {
    return 'IVA ($percent)';
  }

  @override
  String get pricingFoodCostLabel => 'Food cost %';

  @override
  String get pricingMarkupLabel => 'Ricarico % sul costo';

  @override
  String get pricingGrossProfitLabel => 'Guadagno / piatto';

  @override
  String pricingFormulaAnalyze(
    String gross,
    String vat,
    String net,
    String cost,
    String profit,
  ) {
    return 'Ricavo netto    = $gross ÷ (1 + $vat IVA) = **$net**\nGuadagno/piatto = $net − $cost = **$profit**\nFood cost %     = $cost ÷ $net';
  }

  @override
  String pricingOverTargetWarning(String target) {
    return 'Sopra il tuo obiettivo food cost del $target.';
  }

  @override
  String pricingWithinTarget(String target) {
    return 'Entro il tuo obiettivo food cost del $target.';
  }

  @override
  String get productionSummaryTitle => 'Porzioni massime dalle scorte';

  @override
  String get productionFormulaSummary =>
      'Scorta utile = Acquistato × Resa %\nPorzioni max = minimo (Scorta utile ÷ Dose / porzione)\nAvanzo       = Scorta utile − (Porzioni × Dose / porzione)';

  @override
  String get productionLimitingLabel => 'Finisce per primo';

  @override
  String get productionPlanHeading => 'Pianifica produzione e avanzi';

  @override
  String get productionPlanPortionsLabel => 'Porzioni da preparare';

  @override
  String productionSetToMax(int count) {
    return 'Max ($count)';
  }

  @override
  String get productionAvailableColumn => 'Scorta utile';

  @override
  String get productionNeededColumn => 'Necessario';

  @override
  String get productionLeftoverColumn => 'Avanzo';

  @override
  String productionShortageBadge(String amount) {
    return 'Mancano $amount';
  }

  @override
  String productionAllowsLabel(String amount) {
    return 'Copre $amount';
  }

  @override
  String get settingsTitle => 'Impostazioni';

  @override
  String get settingsHintBanner =>
      'Valori predefiniti usati nelle formule: l\'IVA viene aggiunta ai prezzi suggeriti e tolta dal prezzo di menu prima di calcolare il guadagno; il fattore Q copre sale, olio e spezie non pesati.';

  @override
  String get settingsWorkspaceNameLabel => 'Nome ristorante / cucina';

  @override
  String get settingsCurrencyLabel => 'Valuta (codice ISO, es. EUR)';

  @override
  String get settingsVatLabel => 'IVA predefinita (%)';

  @override
  String get settingsTargetFoodCostLabel => 'Obiettivo food cost (%)';

  @override
  String get settingsDefaultQFactorLabel => 'Fattore Q predefinito (%)';

  @override
  String get helpVatTitle => 'IVA';

  @override
  String get helpVatBody =>
      'Imposta inclusa nei prezzi di menu (es. 10% per la ristorazione in Italia). Scandaglio aggiunge l\'IVA quando suggerisce un prezzo di menu e la scorpora prima di calcolare ricavo netto, guadagno e food cost %.';

  @override
  String get helpVatTooltip => 'Spiega IVA';

  @override
  String get helpQFactorTitle => 'Fattore Q (margine condimenti)';

  @override
  String get helpQFactorBody =>
      'Piccola percentuale extra (di solito 2–5%) aggiunta al costo degli ingredienti pesati per coprire sale, pepe, olio di cottura o spezie non dosati. Imposta 0% se pesi tutto direttamente.';

  @override
  String get helpQFactorTooltip => 'Spiega fattore Q';

  @override
  String get helpPortionScalingTitle => 'Porzioni base e porzioni desiderate';

  @override
  String get helpPortionScalingBody =>
      'Ricetta base indica quante porzioni producono le dosi salvate (es. una teglia di lasagne = 8, o un piatto singolo = 1) e determina il Costo / piatto.\n\nPorzioni desiderate ricalcola temporaneamente dosi e costo del lotto per la preparazione (es. 25 piatti per il servizio) senza modificare la ricetta salvata.';

  @override
  String get helpPortionScalingTooltip =>
      'Spiega porzioni base e porzioni desiderate';

  @override
  String get helpUsableYieldTitle => 'Resa utile';

  @override
  String get helpUsableYieldBody =>
      '100% = nessuno scarto, 90% = 10% di scarto (es. cotenna, ossa o bucce rimosse).\n\nInserisci la parte utile in % oppure passa all\'unità (es. g) per scrivere quanto resta dopo la pulizia. Una resa più bassa aumenta il costo utile unitario (es. 18 €/kg al 90% → 20 €/kg utile).';

  @override
  String get helpUsableYieldTooltip => 'Spiega resa utile';

  @override
  String get helpPurchasePacksTitle => 'Confezioni × Formato';

  @override
  String get helpPurchasePacksBody =>
      'Confezioni (n.) indica quanti cartoni, bottiglie o pacchi hai comprato (es. 5).\n\nFormato è la quantità in ogni confezione nell\'unità scelta (es. 250 ml ciascuno).\n\nEsempio: 5 × 250 ml = 1,25 l totali. Il totale riga è quanto hai pagato per tutte le 5 confezioni.';

  @override
  String get helpPurchasePacksTooltip => 'Spiega confezioni e formato';

  @override
  String get settingsCostingMethodLabel => 'Metodo di calcolo costo';

  @override
  String get settingsSaved => 'Impostazioni salvate.';

  @override
  String get settingsAppearanceHeading => 'Aspetto e lingua';

  @override
  String get settingsKitchenHeading => 'Impostazioni cucina';

  @override
  String get settingsThemeLabel => 'Tema';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Chiaro';

  @override
  String get themeDark => 'Scuro';

  @override
  String get themeToggleTooltip => 'Cambia tema chiaro o scuro';

  @override
  String get settingsLanguageLabel => 'Lingua';

  @override
  String get languageEnglish => 'English';

  @override
  String get languageItalian => 'Italiano';

  @override
  String get languageSwitchTooltip => 'Cambia lingua (English / Italiano)';

  @override
  String get onboardingStepPantry => '1. Ingredienti';

  @override
  String get onboardingStepPantrySub => 'Prodotti e resa utile %';

  @override
  String get onboardingStepPurchases => '2. Acquisti';

  @override
  String get onboardingStepPurchasesSub => 'Scontrini, prezzi e scorte';

  @override
  String get onboardingStepRecipes => '3. Ricette';

  @override
  String get onboardingStepRecipesSub => 'Costo a piatto, guadagno e avanzi';

  @override
  String get guideTitle => 'Come funziona Scandaglio';

  @override
  String get guideWorkflowHeading => 'Come si collegano le sezioni';

  @override
  String get guideDiagramTitle => 'Come si collegano i dati';

  @override
  String get guideDiagramSubtitle =>
      'Inizia da qualsiasi punto e modifica in ogni momento: ogni cambiamento ricalcola costo piatto, guadagno e scorte in tempo reale. Tocca una scheda per aprirla.';

  @override
  String get guideDiagramLegendBidirectional =>
      'Sincronizzazione bidirezionale';

  @override
  String get guideDiagramLegendOptional => 'Accesso opzionale';

  @override
  String get guideDiagramLegendInteractive => 'Tocca una scheda per aprire';

  @override
  String guideDiagramOpenNodeSemantics(String section) {
    return 'Apri $section';
  }

  @override
  String get guideShowMermaidSource => 'Mostra .mmd';

  @override
  String get guideHideMermaidSource => 'Nascondi .mmd';

  @override
  String get guideChartTitle =>
      'Come si divide un prezzo di menu (esempio Carbonara)';

  @override
  String get guideChartSubtitle => 'Prezzo di menu: 12,00 € IVA 10% incl.';

  @override
  String get guideChartCostSegment => 'Costo piatto 2,04 € (17%)';

  @override
  String get guideChartVatSegment => 'IVA 10% 1,09 € (9%)';

  @override
  String get guideChartProfitSegment => 'Guadagno 8,87 € (74%)';

  @override
  String get guideStep1Title => 'Ricette — cuore del food cost';

  @override
  String get guideStep1Body =>
      'Inizia direttamente da qui o torna in qualsiasi momento per modificare piatti, dosi e prezzi diretti. I nuovi ingredienti vengono salvati automaticamente in dispensa e aggiornano prezzi e scorte.';

  @override
  String get guideAreaAiTitle =>
      'Bozza AI — avvia una ricetta in pochi secondi';

  @override
  String get guideAreaAiBody =>
      'Descrivi un piatto a parole tue per precompilare ingredienti, dosi e prezzi stimati direttamente nell\'editor Ricette, poi correggi ogni numero prima di salvare.';

  @override
  String get guideStep2Title =>
      'Prezzo e guadagno — obiettivi e prezzi di menu';

  @override
  String get guideStep2Body =>
      'Modifica l\'obiettivo food cost % di una ricetta o applica il prezzo suggerito IVA inclusa in ogni momento per salvarlo sul piatto e vedere il guadagno netto.';

  @override
  String get guideStep3Title =>
      'Ingredienti — dispensa, prezzi diretti e resa %';

  @override
  String get guideStep3Body =>
      'Inizia preparando la dispensa oppure rifinisci i prodotti salvati dalle ricette. Aggiornare prezzo diretto, scarto % o conversioni ricalcola tutte le ricette collegate.';

  @override
  String get guideStep4Title => 'Acquisti — scontrini, costi reali e scorte';

  @override
  String get guideStep4Body =>
      'Registra scontrini o forniture prima o dopo aver creato le ricette (creando anche nuovi ingredienti al volo). Gli acquisti aggiornano i costi unitari e attivano porzioni massime, cosa finisce prima e avanzi.';

  @override
  String get mathTaxSymbol => 'IVA';

  @override
  String get mathSymPaidTotal =>
      'Importo totale pagato per l\'articolo sullo scontrino';

  @override
  String get mathSymBoughtQty =>
      'Quantità totale acquistata (in g, ml o pezzi)';

  @override
  String get mathSymPaidUnitCost =>
      'Prezzo pagato per unità base prima della pulizia';

  @override
  String get mathSymYield =>
      'Parte utilizzabile dopo pulizia o rifilatura (es. 90% = 0,90)';

  @override
  String get mathSymLineQty =>
      'Quantità pulita e utilizzabile di ogni ingrediente nella ricetta';

  @override
  String get mathSymLineUnitCost => 'Costo unitario utile di ogni ingrediente';

  @override
  String get mathSymSeasoningBuffer =>
      'Piccola % extra per sale, olio e spezie non pesati (es. 3% = 0,03)';

  @override
  String get mathSymPortions => 'Numero di porzioni prodotte dalla ricetta';

  @override
  String get mathSymPlateCost => 'Costo totale degli ingredienti per un piatto';

  @override
  String get mathSymMarkup =>
      'Percentuale aggiunta sopra il costo del piatto (es. +200% = 2,00)';

  @override
  String get mathSymTargetFc =>
      'Quota di food cost desiderata sul prezzo netto (es. 28% = 0,28)';

  @override
  String get mathSymVat =>
      'Aliquota IVA applicata al prezzo di menu (es. 10% = 0,10)';

  @override
  String get mathSymMenuPrice =>
      'Prezzo di vendita scritto sul menu (IVA inclusa)';

  @override
  String get mathSymNetPrice =>
      'Ricavo reale che ti resta per piatto tolta l\'IVA';

  @override
  String get mathSymProfit =>
      'Guadagno lordo per piatto (prima di personale, affitto e utenze)';

  @override
  String get mathSymStock =>
      'Scorta utile disponibile in cucina per ogni ingrediente';

  @override
  String get mathSymDosePerPlate =>
      'Dose utile di ogni ingrediente necessaria per 1 piatto';

  @override
  String get mathSymMaxPlates =>
      'Numero massimo di piatti interi preparabili (arrotondato per difetto)';

  @override
  String get mathSymLeftover =>
      'Scorta utile residua dopo aver preparato N piatti';

  @override
  String get mathOptionMarkupLabel => 'Opzione 1 — Aggiungendo una % sul costo';

  @override
  String get mathOptionFoodCostLabel =>
      'Opzione 2 — Fissando un obiettivo food cost %';

  @override
  String get mathOptionGrossLabel => 'Prezzo finale in menu (IVA inclusa)';

  @override
  String get guideFormulasHeading => 'Formule usate nell\'app';

  @override
  String get guideFormulaPaidUnitTitle =>
      'Prezzo unitario pagato (dagli Acquisti)';

  @override
  String get guideFormulaPaidUnitExpr =>
      'Prezzo unitario pagato = Totale riga ÷ Quantità totale acquistata';

  @override
  String get guideFormulaPaidUnitExample =>
      '6 × 1 l di Latte a **12,00 €** → 12,00 € ÷ 6 l = **2,00 € / l**';

  @override
  String get guideFormulaUsableUnitTitle =>
      'Costo unitario utile (corretto per lo scarto)';

  @override
  String get guideFormulaUsableUnitExpr =>
      'Costo unitario utile = Prezzo unitario pagato ÷ Resa %';

  @override
  String get guideFormulaUsableUnitExample =>
      'Guanciale a **18,00 €/kg** con **resa 90%** (10% scarto) → 18,00 € ÷ 0,90 = **20,00 € / kg utile**';

  @override
  String get guideFormulaPlateCostTitle => 'Costo per piatto';

  @override
  String get guideFormulaPlateCostExpr =>
      'Subtotale      = Somma di (Dose utile × Costo utile)\nTotale lotto   = Subtotale × (1 + Fattore Q %)\nCosto / piatto = Totale lotto ÷ Porzioni';

  @override
  String get guideFormulaPlateCostExample =>
      'Carbonara: **1,98 €** × 1,03 (3% fattore Q) ÷ 1 porzione = **2,04 € / piatto**';

  @override
  String get guideFormulaSuggestPriceTitle => 'Prezzo di menu suggerito';

  @override
  String get guideFormulaSuggestPriceExpr =>
      'Aggiungi % sul costo → Netto = Costo × (1 + %)\nObiettivo food cost  → Netto = Costo ÷ Food cost %\nPrezzo di menu       → Lordo = Netto × (1 + IVA %)';

  @override
  String get guideFormulaSuggestPriceExample =>
      'Piatto da **2,04 €** con food cost **28%** → **7,28 € netto** × 1,10 (IVA 10%) = **8,01 € in menu**';

  @override
  String get guideFormulaProfitTitle =>
      'Guadagno e food cost % dal prezzo di menu';

  @override
  String get guideFormulaProfitExpr =>
      'Ricavo netto    = Prezzo menu ÷ (1 + IVA %)\nGuadagno/piatto = Ricavo netto − Costo piatto\nFood cost %     = Costo piatto ÷ Ricavo netto\nRicarico %      = Guadagno ÷ Costo piatto';

  @override
  String get guideFormulaProfitExample =>
      '**12,00 €** in menu (IVA 10%) → **10,91 € netto** − 2,04 € = **8,87 € guadagno** (**18,7%** food cost)';

  @override
  String get guideFormulaStockTitle => 'Porzioni dalle scorte e avanzi';

  @override
  String get guideFormulaStockExpr =>
      'Scorta utile = Acquistato × Resa %\nPorzioni max = minimo (Scorta utile ÷ Dose / porzione)\nAvanzo       = Scorta utile − (Porzioni × Dose / porzione)';

  @override
  String get guideFormulaStockExample =>
      '1 kg Spaghetti (100 g/piatto → **10**) limita a **10 piatti**; 900 g Guanciale utile − 400 g = **500 g di avanzo**';

  @override
  String get sampleSpaghetti => 'Spaghetti';

  @override
  String get sampleGuanciale => 'Guanciale';

  @override
  String get samplePecorino => 'Pecorino Romano';

  @override
  String get sampleEggs => 'Uova';

  @override
  String get sampleCategoryPasta => 'Pasta';

  @override
  String get sampleCategoryMeat => 'Salumi';

  @override
  String get sampleCategoryDairy => 'Formaggi e latticini';

  @override
  String get sampleCategoryEggs => 'Uova';

  @override
  String get sampleSupplier => 'Mercato locale';

  @override
  String get sampleRecipeName => 'Spaghetti alla carbonara';

  @override
  String get sampleRecipeNotes =>
      'Esempio di riferimento da DOMAIN.md (resa guanciale 90%, fattore Q 3%, IVA 10%).';

  @override
  String get syncCardTitle => 'Account e sincronizzazione cloud';

  @override
  String get syncCardSubtitle =>
      'Accedi con lo stesso account su Mac, iPhone e Linux per tenere sincronizzati ricette, ingredienti e acquisti. Tutto resta salvato anche offline.';

  @override
  String get syncModeSignIn => 'Accedi';

  @override
  String get syncModeSignUp => 'Crea account';

  @override
  String get syncEmailLabel => 'Email';

  @override
  String get syncPasswordLabel => 'Password';

  @override
  String get syncShowPasswordTooltip => 'Mostra password';

  @override
  String get syncHidePasswordTooltip => 'Nascondi password';

  @override
  String get syncSignInButton => 'Accedi';

  @override
  String get syncSignUpButton => 'Crea account';

  @override
  String get syncSignOutButton => 'Esci';

  @override
  String get syncNowButton => 'Sincronizza ora';

  @override
  String get syncStatusSignedOut => 'Solo locale';

  @override
  String get syncStatusSyncing => 'Sincronizzazione…';

  @override
  String get syncStatusSynced => 'Sincronizzato';

  @override
  String get syncStatusOffline => 'Offline';

  @override
  String get syncStatusError => 'Errore di sincronizzazione';

  @override
  String syncSignedInAs(String email) {
    return 'Connesso come $email';
  }

  @override
  String syncLastSyncedAt(String timestamp) {
    return 'Ultima sincronizzazione $timestamp';
  }

  @override
  String get syncNeverSynced => 'Non ancora sincronizzato';

  @override
  String get syncOfflineNotice =>
      'Sembri offline. Le modifiche sono salvate al sicuro su questo dispositivo e si sincronizzeranno automaticamente al ritorno online.';

  @override
  String syncConfirmationRequired(String email) {
    return 'Account creato per $email. Controlla la casella email per confermare l\'indirizzo, poi accedi.';
  }

  @override
  String get syncCompletedSnack => 'Workspace sincronizzato.';

  @override
  String get syncSignedOutSnack =>
      'Disconnesso. I dati locali restano su questo dispositivo.';

  @override
  String get syncNotEnabledNotice =>
      'La sincronizzazione cloud non è attiva in questa build. Ricette, ingredienti e acquisti restano salvati localmente su questo dispositivo.';

  @override
  String get syncAuthInvalidCredentials => 'Email o password errati.';

  @override
  String get syncAuthEmailNotConfirmed =>
      'Conferma l\'indirizzo email dal link ricevuto prima di accedere.';

  @override
  String get syncAuthUserAlreadyExists =>
      'Esiste già un account con questa email. Prova ad accedere.';

  @override
  String get syncAuthWeakPassword =>
      'Password troppo corta — usa almeno 6 caratteri.';

  @override
  String get syncAuthSamePassword =>
      'Scegli una password diversa da quella attuale.';

  @override
  String get syncAuthInvalidEmail => 'Inserisci un indirizzo email valido.';

  @override
  String get syncAuthRateLimited =>
      'Attendi un minuto prima di richiedere un\'altra email.';

  @override
  String get syncAuthNetworkError =>
      'Impossibile contattare Supabase ora. Controlla la connessione internet.';

  @override
  String get syncAuthNotConfigured =>
      'Configura prima la connessione Supabase.';

  @override
  String get syncAuthUnknownError =>
      'Impossibile completare l\'autenticazione. Riprova.';

  @override
  String get syncRemoteError =>
      'Sincronizzazione non riuscita. Riprova tra un momento.';

  @override
  String get syncEmailPasswordRequired => 'Inserisci sia email che password.';

  @override
  String get syncForgotPasswordButton => 'Password dimenticata?';

  @override
  String get syncForgotPasswordDialogTitle => 'Reimposta la password';

  @override
  String get syncForgotPasswordDialogBody =>
      'Inserisci l\'email del tuo account per ricevere il link di recupero. Apri il link dalla tua casella per scegliere una nuova password, poi torna qui per accedere.';

  @override
  String get syncForgotPasswordSendButton => 'Invia link di recupero';

  @override
  String syncResetEmailSentNotice(String email) {
    return 'Se esiste un account per $email, abbiamo inviato il link di recupero. Aprilo per impostare una nuova password, poi accedi.';
  }

  @override
  String get syncChangePasswordButton => 'Cambia password';

  @override
  String get syncChangePasswordDialogTitle => 'Cambia password';

  @override
  String get syncNewPasswordLabel => 'Nuova password';

  @override
  String get syncConfirmPasswordLabel => 'Conferma nuova password';

  @override
  String get syncPasswordMismatchError => 'Le password non coincidono.';

  @override
  String get syncPasswordUpdatedSnack => 'Password aggiornata.';

  @override
  String get navGuideShort => 'Guida';

  @override
  String get settingsTextSizeLabel => 'Dimensione testo';

  @override
  String get settingsTextSizeDecreaseTooltip => 'Riduci dimensione testo';

  @override
  String get settingsTextSizeIncreaseTooltip => 'Aumenta dimensione testo';

  @override
  String get settingsTextSizeReset => 'Ripristina';

  @override
  String get settingsTextSizePreviewTitle => 'Spaghetti alla carbonara';

  @override
  String get settingsTextSizePreviewSubtitle =>
      'Costo piatto 2,04 € · Menu 12,00 € · 18,7% food cost';

  @override
  String updateSidebarPill(String version) {
    return '$version disponibile';
  }

  @override
  String get updateDismissTooltip => 'Nascondi avviso aggiornamento';

  @override
  String updateBadgeSemanticLabel(String version) {
    return 'Aggiornamento $version disponibile';
  }

  @override
  String get updateCardTitle => 'App e aggiornamenti';

  @override
  String updateCurrentVersionLabel(String version) {
    return 'Versione installata $version';
  }

  @override
  String get updateStatusChecking => 'Verifica…';

  @override
  String get updateStatusUpdating => 'Aggiornamento…';

  @override
  String get updateStatusUpToDate => 'Aggiornata';

  @override
  String updateStatusAvailable(String version) {
    return '$version disponibile';
  }

  @override
  String get updateCheckNowButton => 'Controlla ora';

  @override
  String get updateCheckFailedNotice =>
      'Impossibile contattare GitHub ora. Riprova quando sei online.';

  @override
  String updateAvailableHeadline(String version) {
    return 'Scandaglio $version è pronto';
  }

  @override
  String get updateActionMacos => 'Aggiorna ora';

  @override
  String get updateActionIos => 'Apri SideStore';

  @override
  String get updateActionOpenRelease => 'Apri release';

  @override
  String get updateReleaseNotesButton => 'Note di rilascio';

  @override
  String get updateHintMacos =>
      'Scarica e installa automaticamente la nuova versione macOS, poi riapre Scandaglio senza toccare i dati locali.';

  @override
  String get updateHintWindows =>
      'Scarica e installa automaticamente la nuova versione Windows, poi riavvia Scandaglio senza toccare i dati locali.';

  @override
  String get updateHintIos =>
      'Collegati al Wi-Fi con la VPN WireGuard di SideStore attiva, poi apri SideStore, trascina verso il basso per aggiornare la sorgente e tocca Aggiorna su Scandaglio.';

  @override
  String get updateIosRequirementsNote =>
      'Nota: per ora iOS può essere aggiornato solo sotto Wi-Fi con la VPN WireGuard di SideStore connessa, da SideStore.';

  @override
  String updateLastCheckedJustNow(String time) {
    return 'Ultimo controllo: adesso · $time';
  }

  @override
  String updateLastCheckedMinutesAgo(int minutes, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: 'Ultimo controllo: $minutes min fa · $time',
      one: 'Ultimo controllo: 1 min fa · $time',
    );
    return '$_temp0';
  }

  @override
  String updateLastCheckedHoursAgo(int hours, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      hours,
      locale: localeName,
      other: 'Ultimo controllo: $hours ore fa · $time',
      one: 'Ultimo controllo: 1 ora fa · $time',
    );
    return '$_temp0';
  }

  @override
  String updateLastCheckedAt(String timestamp) {
    return 'Ultimo controllo: $timestamp';
  }

  @override
  String get updateHintLinux =>
      'Avvia update-scandaglio con avanzamento in diretta per ricompilare e riaprire Scandaglio, oppure esegui il comando qui sotto da qualsiasi terminale.';

  @override
  String get updateHintGeneric => 'Scarica l\'ultima versione da GitHub.';

  @override
  String get updateStageStarting => 'Avvio aggiornamento…';

  @override
  String get updateStageDownloading => 'Download aggiornamento…';

  @override
  String get updateStageBuilding => 'Compilazione app aggiornata…';

  @override
  String get updateStageInstalling => 'Installazione aggiornamento…';

  @override
  String get updateStageRestarting => 'Riavvio di Scandaglio…';

  @override
  String updateBytesProgress(String receivedMb, String totalMb) {
    return '$receivedMb / $totalMb MB';
  }

  @override
  String get updateFailedInlineNotice =>
      'L\'aggiornamento automatico non è andato a buon fine. Riprova o apri la pagina release per installare manualmente.';

  @override
  String get updateMacosStartedSnack =>
      'Aggiornamento di Scandaglio avviato — l\'app si riaprirà al termine.';

  @override
  String get updateMacosFallbackSnack =>
      'Installazione automatica non disponibile — aperta la pagina GitHub della release.';

  @override
  String get updateIosFallbackSnack =>
      'Impossibile aprire SideStore direttamente — aperta la pagina GitHub della release.';

  @override
  String get updateLaunchFailedSnack =>
      'Impossibile avviare l\'aggiornamento o il browser su questo dispositivo.';

  @override
  String get updateCopyCommandTooltip => 'Copia comando';

  @override
  String get updateCommandCopiedSnack =>
      'Comando di aggiornamento copiato negli appunti.';

  @override
  String get recipesAiDraftButton => 'Bozza AI';

  @override
  String get recipesAiShortButton => 'AI';

  @override
  String get aiSettingsTitle => 'Assistente ricette AI';

  @override
  String get aiSettingsSubtitle =>
      'L\'IA Cloud di Scandaglio funziona subito dopo l\'accesso (senza chiave API). Puoi comunque cambiare provider o usare Ollama locale quando vuoi.';

  @override
  String get aiSettingsProviderLabel => 'Provider';

  @override
  String get aiSettingsBaseUrlLabel => 'URL base compatibile OpenAI';

  @override
  String get aiSettingsModelLabel => 'ID modello';

  @override
  String get aiSettingsModelOptionalLabel =>
      'Modello personalizzato (opzionale — vuoto usa il predefinito)';

  @override
  String get aiSettingsApiKeyLabel =>
      'Chiave API (salvata solo su questo dispositivo)';

  @override
  String get aiSettingsApiKeyOptionalLabel => 'Chiave API (opzionale)';

  @override
  String get aiSettingsShowKeyTooltip => 'Mostra chiave API';

  @override
  String get aiSettingsHideKeyTooltip => 'Nascondi chiave API';

  @override
  String get aiSettingsSaveButton => 'Salva endpoint';

  @override
  String get aiSettingsTestButton => 'Testa connessione';

  @override
  String get aiSettingsTestOk =>
      'Connessione riuscita — il modello ha risposto e l\'endpoint è stato salvato.';

  @override
  String get aiSettingsSavedSnack =>
      'Impostazioni endpoint AI salvate su questo dispositivo.';

  @override
  String get aiStatusReady => 'Pronto';

  @override
  String get aiStatusConnected => 'Connesso';

  @override
  String get aiStatusSignInRequired => 'Accedi per usare';

  @override
  String get aiStatusNotConfigured => 'Non configurato';

  @override
  String get aiProviderSupabase =>
      'IA Cloud Scandaglio (integrata — senza chiave API)';

  @override
  String get aiProviderGemini => 'Google Gemini (piano gratuito)';

  @override
  String get aiProviderGroq => 'Groq (veloce, gratuito)';

  @override
  String get aiProviderOpenRouter => 'OpenRouter (modelli :free)';

  @override
  String get aiProviderFeatherless => 'Featherless.ai';

  @override
  String get aiProviderHuggingFace => 'Hugging Face Router';

  @override
  String get aiProviderOllama => 'Ollama (locale / Tailscale)';

  @override
  String get aiProviderCustom => 'Personalizzato compatibile OpenAI';

  @override
  String get aiHintSupabase =>
      'Pronta all\'uso con il tuo account Scandaglio — nessuna chiave API richiesta su iPhone, Mac o Linux. Lascia vuoto il modello per usare quello predefinito.';

  @override
  String get aiHintGemini =>
      'Ottimo piano gratuito su Google AI Studio (aistudio.google.com). Ricette accurate in italiano e inglese.';

  @override
  String get aiHintGroq =>
      'Piano gratuito velocissimo su console.groq.com — ideale per testare bozze al volo.';

  @override
  String get aiHintOpenRouter =>
      'Testa decine di modelli con una sola chiave (openrouter.ai). I modelli con :free sono gratuiti.';

  @override
  String get aiHintFeatherless =>
      'Oltre 50.000 modelli Hugging Face su api.featherless.ai/v1 — incolla qualsiasi ID modello HF.';

  @override
  String get aiHintHuggingFace =>
      'Usa il tuo token HF con suffisso :fastest o :cheapest su router.huggingface.co/v1.';

  @override
  String get aiHintOllama =>
      '100% gratuito e privato, senza chiave API. Usa http://127.0.0.1:11434/v1 in locale o l\'IP Tailscale di Omarchy da iPhone/Mac.';

  @override
  String get aiHintCustom =>
      'Compatibile con Cerebras, Mistral, LM Studio, DeepSeek o qualsiasi endpoint /chat/completions.';

  @override
  String get aiChatTitle => 'Assistente ricette AI';

  @override
  String get aiChatClearTooltip => 'Nuova chat';

  @override
  String get aiChatConfigureTooltip => 'Cambia provider o modello';

  @override
  String get aiChatSignInBanner =>
      'Accedi al tuo account Scandaglio nelle Impostazioni per usare l\'assistente ricette AI.';

  @override
  String get aiChatSignInButton => 'Accedi';

  @override
  String get aiChatSetupBanner =>
      'La creazione di ricette con AI richiede una connessione attiva a Scandaglio Cloud.';

  @override
  String get aiChatOpenSettingsButton => 'Configura';

  @override
  String get aiChatEmptyBody =>
      'Descrivi un piatto, il numero di porzioni o una modifica. Ogni bozza AI si apre nel normale Editor Ricette così puoi correggere dosi, prezzi e salvare.';

  @override
  String get aiChatExamplesHeading => 'Prova un esempio';

  @override
  String get aiChatStarterTiramisu => 'Tiramisù classico per 8 porzioni';

  @override
  String get aiChatStarterRisotto => 'Risotto ai funghi porcini per 1 porzione';

  @override
  String get aiChatStarterBurger => 'Smash burger con patatine per 1 porzione';

  @override
  String get aiChatInputHint => 'Descrivi un piatto o chiedi una modifica…';

  @override
  String get aiChatSendButton => 'Invia';

  @override
  String get aiChatThinking => 'Creo la bozza…';

  @override
  String aiDraftPortionsBadge(String portions) {
    return '$portions porz.';
  }

  @override
  String get aiDraftEditAndSaveButton => 'Modifica e salva ricetta';

  @override
  String get aiErrorNotConfigured =>
      'L\'assistente ricette AI non è disponibile nelle build solo offline.';

  @override
  String get aiErrorAuthRequired =>
      'Accedi in Impostazioni → Account e sincronizzazione cloud per usare l\'IA Cloud di Scandaglio.';

  @override
  String get aiErrorInvalidApiKey =>
      'Il provider ha rifiutato la chiave API (HTTP 401/403). Controlla la chiave nelle Impostazioni.';

  @override
  String get aiErrorRateLimited =>
      'Limite del piano gratuito raggiunto (HTTP 429). Attendi un attimo o cambia modello nelle Impostazioni.';

  @override
  String get aiErrorModelNotFound =>
      'Modello o URL endpoint non trovati (HTTP 404). Controlla ID modello e URL base nelle Impostazioni.';

  @override
  String get aiErrorNetworkError =>
      'Impossibile contattare l\'endpoint AI. Controlla la connessione o verifica che Ollama sia attivo.';

  @override
  String get aiErrorInvalidResponse =>
      'Il modello ha restituito una risposta non leggibile. Riprova o cambia modello.';

  @override
  String get aiErrorServerError =>
      'Il provider AI ha restituito un errore. Riprova tra poco o cambia modello nelle Impostazioni.';

  @override
  String get dataDangerCardTitle => 'Dati e account';

  @override
  String get dataResetLocalTitle => 'Azzera database locale';

  @override
  String get dataResetLocalDescription =>
      'Cancella tutte le ricette, gli acquisti e gli ingredienti salvati su questo dispositivo e riparte da una cucina vuota. Non elimina il tuo account cloud.';

  @override
  String get dataResetLocalButton => 'Azzera database locale';

  @override
  String get dataResetLocalDialogTitle => 'Azzerare il database locale?';

  @override
  String get dataResetLocalDialogBody =>
      'Tutte le ricette, gli acquisti e gli ingredienti salvati su questo dispositivo verranno eliminati definitivamente e verrai disconnesso localmente. Il tuo account cloud rimane intatto.';

  @override
  String get dataResetLocalConfirmButton => 'Azzera dati locali';

  @override
  String get dataResetLocalDoneSnack => 'Database locale azzerato.';

  @override
  String get dataDeleteAccountTitle => 'Elimina account cloud';

  @override
  String dataDeleteAccountDescription(String email) {
    return 'Elimina definitivamente il tuo account Scandaglio ($email) e tutti i dati sincronizzati nel cloud. L\'azione è irreversibile.';
  }

  @override
  String get dataDeleteAccountButton => 'Elimina account';

  @override
  String get dataDeleteAccountDialogTitle =>
      'Eliminare l\'account definitivamente?';

  @override
  String dataDeleteAccountDialogBody(String email) {
    return 'Verranno eliminati definitivamente $email e tutti i workspace cloud di tua proprietà. Scrivi la tua email qui sotto per confermare.';
  }

  @override
  String get dataDeleteAccountConfirmEmailLabel =>
      'Scrivi la tua email per confermare';

  @override
  String get dataDeleteAccountAlsoWipeLocal =>
      'Azzera anche il database locale su questo dispositivo';

  @override
  String get dataDeleteAccountConfirmButton => 'Elimina definitivamente';

  @override
  String get dataDeleteAccountDoneSnack =>
      'Account cloud eliminato. La copia locale resta su questo dispositivo.';

  @override
  String get dataDeleteAccountAndLocalDoneSnack =>
      'Account cloud e database locale eliminati.';

  @override
  String get dataDeleteAccountReauthError =>
      'La sessione è scaduta. Esci e accedi di nuovo, poi riprova a eliminare l\'account.';

  @override
  String get dataDeleteAccountFailedError =>
      'Impossibile eliminare l\'account ora. I dati locali non sono stati toccati — riprova.';
}
