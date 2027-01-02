// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Italian (`it`).
class AppLocalizationsIt extends AppLocalizations {
  AppLocalizationsIt([String locale = 'it']) : super(locale);

  @override
  String get languageName => 'Italiano';

  @override
  String vsLastMonthLabel(String pct) {
    return '$pct% rispetto al mese scorso';
  }

  @override
  String levelStreakLabel(int level, String streak) {
    return 'Livello $level · $streak';
  }

  @override
  String get save => 'SALVA';

  @override
  String get cancel => 'Annulla';

  @override
  String get cancelCaps => 'ANNULLA';

  @override
  String get deleteCaps => 'ELIMINA';

  @override
  String get done => 'FATTO';

  @override
  String get set => 'Imposta';

  @override
  String get home => 'HOME';

  @override
  String get progress => 'PROGRESSI';

  @override
  String get exercises => 'ESERCIZI';

  @override
  String get settings => 'IMPOSTAZIONI';

  @override
  String get today => 'OGGI';

  @override
  String get thisWeek => 'QUESTA SETTIMANA';

  @override
  String get recommended => 'CONSIGLIATI';

  @override
  String get goal => 'OBIETTIVO';

  @override
  String get volume => 'VOLUME';

  @override
  String get setsToday => 'SERIE OGGI';

  @override
  String get prs => 'RECORD';

  @override
  String get todaysFocus => 'FOCUS DI OGGI';

  @override
  String get todaysRoutine => 'ROUTINE DI OGGI';

  @override
  String get startWorkout => 'INIZIA ALLENAMENTO';

  @override
  String get routines => 'ROUTINE';

  @override
  String get tools => 'STRUMENTI';

  @override
  String get firstSessionHint => 'Scegli i muscoli e registra la prima sessione';

  @override
  String exerciseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n esercizi', one: '$n esercizio');
    return '$_temp0';
  }

  @override
  String get pushDay => 'GIORNO DI SPINTA';

  @override
  String get pullDay => 'GIORNO DI TRAZIONE';

  @override
  String get legDay => 'GIORNO GAMBE';

  @override
  String get pushFocus => 'Petto · Spalle · Tricipiti';

  @override
  String get pullFocus => 'Schiena · Bicipiti · Trapezi';

  @override
  String get legFocus => 'Quadricipiti · Femorali · Glutei';

  @override
  String get train => 'ALLENATI';

  @override
  String get step1 => 'PASSO 1 DI 2';

  @override
  String get step2 => 'PASSO 2 DI 2';

  @override
  String get chooseFocus => 'SCEGLI IL FOCUS';

  @override
  String get buildSession => 'CREA LA SESSIONE';

  @override
  String get tapMuscles => 'Tocca i muscoli da allenare, fronte e schiena.';

  @override
  String get continueBtn => 'CONTINUA';

  @override
  String get nothingForFocus => 'Niente per questo focus, per ora';

  @override
  String get goBackPick => 'Torna indietro e scegli un muscolo con esercizi nella libreria.';

  @override
  String pickedHint(int n) {
    return 'Ti abbiamo preparato una sessione. Tocca per aggiungere o togliere uno dei $n.';
  }

  @override
  String get pickAnExercise => 'SCEGLI UN ESERCIZIO';

  @override
  String get searchAllExercises => 'Cerca un esercizio…';

  @override
  String get noExercisesMatch => 'Nessun esercizio trovato';

  @override
  String get createItInstead => 'Crealo come esercizio personale';

  @override
  String startCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n ESERCIZI', one: '$n ESERCIZIO');
    return 'INIZIA · $_temp0';
  }

  @override
  String get inProgress => 'IN CORSO';

  @override
  String get paused => 'IN PAUSA';

  @override
  String get last => 'ULTIMO';

  @override
  String get rest => 'RIPOSO';

  @override
  String get skip => 'SALTA';

  @override
  String get addSet => '+ AGGIUNGI SERIE';

  @override
  String get finishSession => 'TERMINA SESSIONE';

  @override
  String get setDone => 'SERIE FATTA';

  @override
  String get nextExercise => 'PROSSIMO ESERCIZIO';

  @override
  String get dropExerciseAction => 'Togli l\'esercizio';

  @override
  String get restOff => 'Spento';

  @override
  String get miniRest => 'Recupero in rest-pause e cluster';

  @override
  String get miniRestHint => 'Prima di serie rest-pause o cluster';

  @override
  String get gymPass => 'Pass palestra';

  @override
  String get gymPassEmpty => 'Tieni qui il codice della tua palestra ed entra senza tessera';

  @override
  String get gymPassAdd => 'Aggiungi pass';

  @override
  String get gymPassScan => 'Fotografa il codice';

  @override
  String get gymPassScanHint => 'Con la fotocamera del telefono';

  @override
  String get gymPassPhoto => 'Da una foto o uno screenshot';

  @override
  String get gymPassPhotoHint => 'Per esempio, uno screenshot dall\'app della tua palestra';

  @override
  String get gymPassType => 'Scrivi il numero';

  @override
  String get gymPassTypeHint => 'Per i codici a barre: il numero stampato sotto';

  @override
  String get gymPassNotFound => 'Nessun QR in quell\'immagine. Prova con una più nitida o scrivi il numero.';

  @override
  String get gymPassName => 'Nome della palestra';

  @override
  String get gymPassDefaultName => 'La mia palestra';

  @override
  String get gymPassCode => 'Codice';

  @override
  String get gymPassFormat => 'Tipo di codice';

  @override
  String get gymPassInvalid => 'Questo numero non va bene per questo tipo di codice';

  @override
  String get gymPassShowHint => 'Avvicinalo al lettore. La luminosità sale da sola.';

  @override
  String get gymPassDeleted => 'Pass eliminato';

  @override
  String get gymPassEdit => 'Modifica pass';

  @override
  String get gymPassShow => 'Mostra all\'ingresso';

  @override
  String get gymPassPrivate => 'Resta solo sul tuo telefono. Non viene caricato niente.';

  @override
  String get gymPassColor => 'Colore';

  @override
  String get gymPassRescan => 'Leggi di nuovo il codice';

  @override
  String get gymPassReading => 'Lettura del codice…';

  @override
  String get gymPassSettingHint => 'La tua tessera della palestra nel profilo';

  @override
  String get gymPassMember => 'Socio';

  @override
  String get widgetHintActivity => 'La tua mappa dei giorni di allenamento';

  @override
  String get widgetHintStats => 'Serie, volume e sessioni di questa settimana';

  @override
  String get widgetHintBody => 'I muscoli che hai allenato';

  @override
  String get widgetHintToday => 'A colpo d\'occhio: ti sei allenato oggi?';

  @override
  String get widgetHintWeek => 'Il piano della settimana, giorno per giorno';

  @override
  String get supportHintBug => 'Dimmi cosa si è rotto, su GitHub';

  @override
  String get supportHintFeature => 'Proponi un\'idea per l\'app';

  @override
  String get supportHintStar => 'Aiuta più persone a trovarla';

  @override
  String get supportHintCoffee => 'Sostiene lo sviluppo. Gratis e senza pubblicità';

  @override
  String get bodyweightNoteHint => 'Aggiungi una nota: come ti senti, cosa stai provando… (facoltativa)';

  @override
  String exerciseUnitSwitch(String unit) {
    return 'Usa $unit per questo esercizio';
  }

  @override
  String get setCol => '#';

  @override
  String get repsCol => 'REPS';

  @override
  String weightCol(String unit) {
    return 'PESO ($unit)';
  }

  @override
  String get repsTitle => 'RIPETIZIONI';

  @override
  String weightTitle(String unit) {
    return 'PESO ($unit)';
  }

  @override
  String get sessionComplete => 'ALLENAMENTO REGISTRATO';

  @override
  String get finishHeadlinePr => 'Nuovo record personale';

  @override
  String get finishHeadlineGoal => 'Obiettivo settimanale raggiunto';

  @override
  String get finishHeadlineStreak => 'Serie attiva';

  @override
  String get finishHeadlineDefault => 'Un altro in cascina';

  @override
  String finishBodyPr(int prs) {
    String _temp0 = intl.Intl.pluralLogic(
      prs,
      locale: localeName,
      other: '$prs esercizi',
      one: 'un esercizio',
    );
    return 'Hai sollevato più che mai in $_temp0. Ora è nei tuoi record.';
  }

  @override
  String get finishBodyGoal => 'Hai fatto le sessioni che ti eri prefissato questa settimana.';

  @override
  String finishBodyStreak(int streak) {
    return '$streak giorni di fila. La parte difficile è non fermarsi.';
  }

  @override
  String get finishBodyDefault => 'Registrato e contato. La costanza è ciò che fa muovere i numeri.';

  @override
  String get vsLastTime => 'RISPETTO ALL\'ULTIMA VOLTA';

  @override
  String get firstTime => 'Prima volta registrata';

  @override
  String prCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nuovi record',
      one: '$n nuovo record',
    );
    return '$_temp0';
  }

  @override
  String get duration => 'DURATA';

  @override
  String get setsCaps => 'SERIE';

  @override
  String exerciseXofY(int i, int n) {
    return 'ESERCIZIO $i DI $n';
  }

  @override
  String get decrease => 'Riduci';

  @override
  String get increase => 'Aumenta';

  @override
  String markSet(int n) {
    return 'Segna la serie $n come fatta';
  }

  @override
  String get pauseWorkout => 'Metti in pausa l\'allenamento';

  @override
  String get resumeWorkout => 'Riprendi l\'allenamento';

  @override
  String get discardTitle => 'Scartare l\'allenamento?';

  @override
  String get discardBody => 'Le serie di questa sessione andranno perse.';

  @override
  String get keepTraining => 'Continua ad allenarti';

  @override
  String get discard => 'Scarta';

  @override
  String get notifRestChannel => 'Timer di recupero';

  @override
  String get notifRestChannelWhy => 'Ti avvisa quando il recupero tra le serie è finito';

  @override
  String get notifAlertChannel => 'Timer di recupero (avviso)';

  @override
  String get notifAlertChannelWhy => 'Mostra un avviso appena finisce il recupero';

  @override
  String get restOverTitle => 'Recupero finito';

  @override
  String get restOverBody => 'Dacci dentro, la prossima serie ti aspetta.';

  @override
  String get allTimeSessions => 'SESSIONI';

  @override
  String get allTimeTime => 'TEMPO';

  @override
  String get allTimeSets => 'SERIE';

  @override
  String get consistency => 'COSTANZA';

  @override
  String sessionsLogged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessioni registrate',
      one: '$n sessione registrata',
    );
    return '$_temp0';
  }

  @override
  String streakDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'giorni', one: 'giorno');
    return 'serie di $n $_temp0';
  }

  @override
  String get bodyweight => 'PESO CORPOREO';

  @override
  String get logBodyweight => 'REGISTRA PESO';

  @override
  String get trackWeight => 'Monitora il tuo peso nel tempo';

  @override
  String get muscleMap => 'MAPPA MUSCOLARE';

  @override
  String get days7 => '7G';

  @override
  String get days30 => '30G';

  @override
  String get days90 => '90G';

  @override
  String get days365 => '1A';

  @override
  String get daysAll => 'Tutto';

  @override
  String get weeklyAvgTitle => 'Media settimanale';

  @override
  String weekOfDate(String date) {
    return 'Settimana del $date';
  }

  @override
  String weightChangeRange(String change) {
    return '$change in questo periodo';
  }

  @override
  String get heatLow => 'Non toccato';

  @override
  String get heatHigh => 'Volume pieno';

  @override
  String get muscleMapEmpty => 'Registra una sessione e il tuo corpo si illumina qui.';

  @override
  String get muscleMapHint => 'Tocca un muscolo per vedere come ha lavorato.';

  @override
  String muscleMapBehind(String names) {
    return 'Stai trascurando: $names';
  }

  @override
  String ofTarget(int pct) {
    return '$pct% dell\'obiettivo';
  }

  @override
  String get muscleSplit => 'DISTRIBUZIONE MUSCOLARE';

  @override
  String get personalRecords => 'RECORD PERSONALI';

  @override
  String get strength1rm => 'FORZA · MASSIMALE STIMATO';

  @override
  String get strengthEmpty => 'Registra un esercizio due volte e qui vedrai la sua curva di forza.';

  @override
  String oneRmEst(String w) {
    return 'Massimale stim. $w';
  }

  @override
  String get restDayShort => 'Riposo';

  @override
  String get restDay => 'Giorno di riposo, niente registrato.';

  @override
  String get delete => 'Elimina';

  @override
  String get deleteEntry => 'Eliminare questa voce?';

  @override
  String deleteEntryBody(String name) {
    return '\"$name\" verrà rimosso da questo giorno, dai record e dai grafici.';
  }

  @override
  String get bodyweightHistory => 'STORICO';

  @override
  String get exercisesCaps => 'ESERCIZI';

  @override
  String get timeCaps => 'TEMPO';

  @override
  String libraryCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n esercizi nella libreria',
      one: '$n esercizio nella libreria',
    );
    return '$_temp0';
  }

  @override
  String get searchExercises => 'Cerca esercizi';

  @override
  String get muscleFilter => 'MUSCOLO';

  @override
  String get levelFilter => 'LIVELLO';

  @override
  String get kindLabel => 'TIPO';

  @override
  String get kindStrength => 'Forza';

  @override
  String get kindCalisthenics => 'Calisthenics';

  @override
  String get kindCardio => 'Cardio';

  @override
  String get kindStretch => 'Stretching';

  @override
  String get newExercise => 'NUOVO ESERCIZIO';

  @override
  String get exerciseName => 'Nome esercizio';

  @override
  String get equipmentLabel => 'ATTREZZATURA';

  @override
  String get addExercise => 'AGGIUNGI ESERCIZIO';

  @override
  String get advanced => 'AVANZATO';

  @override
  String get demoMedia => 'DEMO';

  @override
  String get addMedia => 'Aggiungi media';

  @override
  String get mediaHint => 'Immagine, GIF o video';

  @override
  String get changeMedia => 'Cambia';

  @override
  String get videoSelected => 'Video selezionato';

  @override
  String get favouritesOnly => 'Preferiti';

  @override
  String get noFavouritesYet => 'Nessun preferito, per ora';

  @override
  String get noFavouritesHint => 'Tocca la stella di un esercizio per tenerlo qui.';

  @override
  String get clearFilters => 'Cancella filtri';

  @override
  String get quickAddAmount => 'Quanto ne hai preso';

  @override
  String get homeCardsTitle => 'Schede della Home';

  @override
  String get homeCardsHint => 'Ciò che attivi appare nella Home';

  @override
  String get homeCardFocus => 'Oggi';

  @override
  String get homeCardSteps => 'Passi';

  @override
  String get homeCardWeek => 'Questa settimana';

  @override
  String get homeCardRoutines => 'Routine';

  @override
  String get homeCardRecommended => 'Consigliati';

  @override
  String get textSizeSetting => 'Dimensione del testo';

  @override
  String get textSizeSmall => 'Piccolo';

  @override
  String get textSizeNormal => 'Normale';

  @override
  String get textSizeLarge => 'Grande';

  @override
  String get textSizeHint => 'Oltre alla dimensione del testo del telefono';

  @override
  String get calmMotionSetting => 'Riduci animazioni';

  @override
  String get calmMotionHint => 'Le schermate appaiono senza scorrere';

  @override
  String get dishArchive => 'Archivia';

  @override
  String get dishUnarchive => 'Ripristina';

  @override
  String get dishArchivedToast => 'Piatto archiviato';

  @override
  String get filterShowLabel => 'Mostra';

  @override
  String get noExercisesFound => 'Nessun esercizio trovato';

  @override
  String get noExercisesHint => 'Prova un\'altra ricerca o cancella i filtri.';

  @override
  String get personalRecord => 'RECORD PERSONALE';

  @override
  String get history => 'STORICO';

  @override
  String get noHistory => 'Nessuna sessione registrata. Allena questo esercizio per creare lo storico.';

  @override
  String get notes => 'NOTE';

  @override
  String get notePlaceholder => 'Spunti, setup, come è andata…';

  @override
  String notHere(String gear, String place) {
    return 'Niente $gear in $place';
  }

  @override
  String get notHereWhy => 'Sostituiscilo con qualcosa che puoi caricare oggi.';

  @override
  String get altHere => 'COSA PUOI FARE QUI';

  @override
  String get places => 'I MIEI POSTI';

  @override
  String get placesHint => 'Dì cosa hai in ogni posto e la libreria mostra solo ciò che puoi fare lì.';

  @override
  String get placeAll => 'Ovunque';

  @override
  String get placeNew => 'Nuovo posto';

  @override
  String get placeNamePlaceholder => 'Casa, palestra, parco…';

  @override
  String get placeGearLabel => 'COSA C\'È LÌ';

  @override
  String placeExercises(int n) {
    return '$n esercizi qui';
  }

  @override
  String get placeEmptyTitle => 'Allenati dove sei';

  @override
  String get placeEmptyBody =>
      'Un posto è la lista degli attrezzi che hai lì. Scegline uno per iniziare e modificalo dopo.';

  @override
  String get placeDeleteTitle => 'Elimina posto';

  @override
  String get placeDeleteBody => 'Va via solo il posto. Esercizi e sessioni restano.';

  @override
  String get placeGym => 'Palestra';

  @override
  String get placeHome => 'Casa';

  @override
  String get placeOutdoors => 'All\'aperto';

  @override
  String get placeFilterLabel => 'POSTO';

  @override
  String get noGearOnly => 'Senza attrezzi';

  @override
  String placeActive(String name) {
    return 'Ti alleni in $name';
  }

  @override
  String get journal => 'DIARIO';

  @override
  String noteCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n note',
      one: '1 nota',
      zero: 'Nessuna nota',
    );
    return '$_temp0';
  }

  @override
  String get noteKindNote => 'Nota';

  @override
  String get noteKindPlan => 'Piano';

  @override
  String get noteKindDone => 'Traguardo';

  @override
  String get noteKindPain => 'Fastidio';

  @override
  String get noteFilterAll => 'Tutte';

  @override
  String get newNote => 'Nuova nota';

  @override
  String get editNote => 'Modifica nota';

  @override
  String get addNote => 'AGGIUNGI NOTA';

  @override
  String get noteEmptyTitle => 'Non hai ancora scritto niente';

  @override
  String get noteEmptyBody => 'Spunti, piani per la prossima volta, come è andata. Con foto o video se vuoi.';

  @override
  String get noteNoneForExercise => 'Nessuna nota su questo esercizio, per ora.';

  @override
  String get noteKindLabel => 'TIPO';

  @override
  String get noteTextLabel => 'NOTA';

  @override
  String get noteDateLabel => 'DATA';

  @override
  String get noteExerciseLabel => 'ESERCIZIO';

  @override
  String get noteMediaLabel => 'FOTO E VIDEO';

  @override
  String get noteGeneral => 'Nessun esercizio';

  @override
  String get noteAttach => 'Allega';

  @override
  String get noteRemoveMedia => 'Rimuovi allegato';

  @override
  String get deleteNoteTitle => 'Elimina nota';

  @override
  String get deleteNoteBody => 'La nota e i suoi allegati vanno via per sempre.';

  @override
  String get noteToday => 'Oggi';

  @override
  String get noteYesterday => 'Ieri';

  @override
  String get noteAllNotes => 'Tutte le note';

  @override
  String get noteCalendar => 'Calendario';

  @override
  String get noteNoneOnDay => 'Niente scritto in questo giorno';

  @override
  String get noteAddOnDay => 'Nota in questo giorno';

  @override
  String get notePrevMonth => 'Mese precedente';

  @override
  String get noteNextMonth => 'Mese successivo';

  @override
  String noteMonthCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n note questo mese',
      one: '1 nota questo mese',
      zero: 'Nessuna nota questo mese',
    );
    return '$_temp0';
  }

  @override
  String get measures => 'MISURE';

  @override
  String get measuresHint => 'Dal collo al polpaccio: guarda come cambia il corpo, non solo il bilanciere.';

  @override
  String measureCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n rilevazioni',
      one: '1 rilevazione',
      zero: 'Niente registrato',
    );
    return '$_temp0';
  }

  @override
  String get measureNoneYet => 'Non ancora registrato';

  @override
  String get measureHistory => 'STORICO';

  @override
  String get measureNeck => 'Collo';

  @override
  String get measureShoulders => 'Spalle';

  @override
  String get measureChest => 'Petto';

  @override
  String get measureArm => 'Braccio';

  @override
  String get measureForearm => 'Avambraccio';

  @override
  String get measureWaist => 'Vita';

  @override
  String get measureHips => 'Fianchi';

  @override
  String get measureThigh => 'Coscia';

  @override
  String get measureCalf => 'Polpaccio';

  @override
  String get measureBodyfat => 'Massa grassa';

  @override
  String get timeline => 'PROGRESSI FOTO';

  @override
  String get hidePhotos => 'Nascondi foto';

  @override
  String get showPhotos => 'Mostra foto';

  @override
  String get timelineHint => 'Stessa posa, stesso posto, stessa luce. Tra un anno non ci crederai.';

  @override
  String get timelineEmptyTitle => 'La prima foto fa partire il cronometro';

  @override
  String photoCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n foto',
      one: '1 foto',
      zero: 'Nessuna foto',
    );
    return '$_temp0';
  }

  @override
  String get poseFront => 'Fronte';

  @override
  String get poseSide => 'Lato';

  @override
  String get poseBack => 'Schiena';

  @override
  String get photoEvery => 'RICORDAMELO';

  @override
  String photoEveryDays(int n) {
    return 'Ogni $n giorni';
  }

  @override
  String get photoEveryOff => 'Mai';

  @override
  String get timelineEvery => 'RAGGRUPPA OGNI';

  @override
  String get custom => 'Altro';

  @override
  String photoNextIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Prossima foto tra $n giorni',
      one: 'Prossima foto domani',
    );
    return '$_temp0';
  }

  @override
  String get photoDueNow => 'Foto in scadenza: falla oggi';

  @override
  String get addTodayPhotos => 'AGGIUNGI LE FOTO DI OGGI';

  @override
  String posePhoto(String pose) {
    return 'Foto $pose';
  }

  @override
  String get compare => 'CONFRONTA';

  @override
  String get compareNeedTwo => 'Scatta la stessa posa in due giorni diversi e potrai confrontarle qui.';

  @override
  String dayNumber(int n) {
    return 'Giorno $n';
  }

  @override
  String daysApart(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni di differenza',
      one: '1 giorno di differenza',
      zero: 'Stesso giorno',
    );
    return '$_temp0';
  }

  @override
  String get deleteEntryTitle => 'Elimina questo giorno';

  @override
  String get deleteDayBody => 'Le sue foto vanno via con lui, per sempre.';

  @override
  String get timelinePhotos => 'Foto';

  @override
  String get timelineBody => 'Mappa muscolare';

  @override
  String get timelineBodyEmpty =>
      'Registra una sessione e la mappa muscolare inizia a riempirsi qui, senza foto.';

  @override
  String get timelineBodyHint => 'Nata dalle tue serie, niente da caricare.';

  @override
  String timelineWindow(String from, String to) {
    return '$from – $to';
  }

  @override
  String sessionCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessioni',
      one: '1 sessione',
      zero: 'Nessuna sessione',
    );
    return '$_temp0';
  }

  @override
  String get notifPhotoChannel => 'Foto di progresso';

  @override
  String get notifPhotoChannelWhy => 'Un promemoria quando è ora della prossima foto.';

  @override
  String get notifPhotoTitle => 'Ora della foto di progresso';

  @override
  String notifPhotoBody(int n) {
    return '$n giorni dall\'ultima. Stessa posa, stessa luce.';
  }

  @override
  String get share => 'CONDIVIDI';

  @override
  String get sharePick => 'Cosa vuoi mostrare?';

  @override
  String get shareStreak => 'Serie e costanza';

  @override
  String get shareBody => 'Muscoli allenati';

  @override
  String get shareCompare => 'Prima e dopo';

  @override
  String get shareHint => 'La scheda nasce sul tuo telefono. Niente esce finché non scegli tu dove mandarla.';

  @override
  String get shareFailed => 'La scheda non si è potuta creare';

  @override
  String get shareWeekOf => 'ULTIMI 7 GIORNI';

  @override
  String get shareStreakLabel => 'GIORNI DI FILA';

  @override
  String get shareSessionsLabel => 'SESSIONI';

  @override
  String get shareVolumeLabel => 'VOLUME';

  @override
  String get restForExercise => 'RECUPERO DI QUESTO ESERCIZIO';

  @override
  String get restUsingDefault => 'Usa il tuo predefinito';

  @override
  String get restCustom => 'Solo per questo';

  @override
  String get setType => 'TIPO DI SERIE';

  @override
  String get setTypeNormal => 'Allenante';

  @override
  String get setTypeWarmup => 'Riscaldamento';

  @override
  String get setTypeDrop => 'Stripping';

  @override
  String get setTypeFailure => 'A cedimento';

  @override
  String get addWarmup => 'RISCALDAMENTO';

  @override
  String platesPerSide(String plates) {
    return 'Per lato: $plates';
  }

  @override
  String get howTo => 'COME SI FA';

  @override
  String get similar => 'SIMILI';

  @override
  String get primaryLabel => 'PRINCIPALE';

  @override
  String get secondaryLabel => 'SECONDARI';

  @override
  String get none => 'Nessuno';

  @override
  String setCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n serie', one: '$n serie');
    return '$_temp0';
  }

  @override
  String volumeSuffix(String v) {
    return '$v di volume';
  }

  @override
  String get weeklyPlan => 'PIANO SETTIMANALE';

  @override
  String get yourRoutines => 'LE TUE ROUTINE';

  @override
  String get noRoutines => 'Nessuna routine, per ora. Creane una e aggiungi gli esercizi.';

  @override
  String get newRoutine => 'NUOVA ROUTINE';

  @override
  String get routineName => 'Nome routine';

  @override
  String get schedule => 'PROGRAMMA';

  @override
  String get addFromList => 'Aggiungi esercizi dalla lista qui sotto.';

  @override
  String get addExercises => 'Aggiungi esercizi';

  @override
  String get deleteRoutine => 'Eliminare questa routine?';

  @override
  String exercisesWithCount(int n) {
    return 'ESERCIZI · $n';
  }

  @override
  String setDay(String day) {
    return 'IMPOSTA $day';
  }

  @override
  String get newRoutineName => 'Nuova routine';

  @override
  String get dragToReorder => 'Trascina la maniglia a puntini per riordinare: è l’ordine in cui ti alleni.';

  @override
  String reorderHandle(String name) {
    return 'Riordina $name';
  }

  @override
  String get removeFromRoutine => 'Rimuovi dalla routine';

  @override
  String get dropExercise => 'Togliere questo esercizio?';

  @override
  String dropExerciseBody(String name) {
    return '\"$name\" esce da questo allenamento. Niente di registrato va perso.';
  }

  @override
  String get drop => 'Togli';

  @override
  String get resetData => 'Elimina tutti i miei dati';

  @override
  String get resetTitle => 'Eliminare tutto?';

  @override
  String get resetBody =>
      'Sessioni, record, routine, note e profilo. Non si può annullare: esporta prima un backup se pensi di volerlo.';

  @override
  String get resetConfirm => 'Elimina tutto';

  @override
  String get resetDone => 'Tutti i dati eliminati';

  @override
  String get support => 'SUPPORTO';

  @override
  String get reportBug => 'Segnala un bug';

  @override
  String get requestFeature => 'Richiedi una funzione';

  @override
  String get starOnGithub => 'Metti una stella su GitHub';

  @override
  String get buyCoffee => 'Offrimi un caffè';

  @override
  String get cantOpenLink => 'Impossibile aprire il link';

  @override
  String get theme => 'Tema';

  @override
  String get darkTheme => 'Scuro';

  @override
  String get lightTheme => 'Chiaro';

  @override
  String get amoledTheme => 'Nero AMOLED';

  @override
  String get editDuration => 'Durata dell’allenamento';

  @override
  String get sessionName => 'Nome dell’allenamento';

  @override
  String get nameWorkout => 'Dagli un nome';

  @override
  String get sessionNameHint => 'es. Gambe, Spinta, Total body';

  @override
  String get secondaryPickHint => 'Tocca gli altri muscoli che lavora questo esercizio.';

  @override
  String get languageLabel => 'Lingua';

  @override
  String get unitsLabel => 'Unità';

  @override
  String get restTimer => 'Recupero';

  @override
  String get alarmBlockedTitle => 'Le notifiche sono spente';

  @override
  String get alarmBlockedBody => 'L\'allarme di recupero non suonerà a schermo bloccato';

  @override
  String get alarmBlockedAction => 'ATTIVA';

  @override
  String get alarmSound => 'Suono allarme';

  @override
  String get alarmDefaultName => 'Predefinito';

  @override
  String get alarmSoundHint => 'Usa il tuo, fino a 15 secondi';

  @override
  String get alarmChoose => 'Scegli un suono…';

  @override
  String get alarmPreview => 'Ascolta il suono attuale';

  @override
  String get alarmReset => 'Torna al predefinito';

  @override
  String get alarmTooLong => 'Quel suono dura più di 15 secondi';

  @override
  String get alarmInvalid => 'Impossibile leggere quel file audio';

  @override
  String alarmChanged(String name) {
    return 'Suono impostato su \"$name\"';
  }

  @override
  String get alarmChangedDefault => 'Tornato al suono predefinito';

  @override
  String get addActivityWidget => 'Aggiungi widget attività';

  @override
  String get addStatsWidget => 'Aggiungi widget statistiche';

  @override
  String get pinUnsupported => 'Aggiungilo dal menu widget del tuo launcher';

  @override
  String get background => 'Sfondo';

  @override
  String get bgNone => 'Nessuno';

  @override
  String get bgDots => 'Puntini';

  @override
  String get bgGrid => 'Griglia';

  @override
  String get exportCsv => 'Esporta allenamenti (CSV)';

  @override
  String get saveToDevice => 'Salva sul dispositivo';

  @override
  String get fileSaved => 'File salvato';

  @override
  String get fileSaveFailed => 'Impossibile esportare il file. Riprova.';

  @override
  String get exportBackup => 'Esporta backup (ZIP)';

  @override
  String get exportGymMane => 'Esporta in GymMane';

  @override
  String get importBackup => 'Importa backup';

  @override
  String get importHint =>
      'Scegli un backup .zip (o il vecchio .json) esportato da GymMane. Sostituirà i dati attuali, media inclusi.';

  @override
  String get importGymMane => 'Importa da GymMane';

  @override
  String get import => 'Importa';

  @override
  String get chooseFile => 'Scegli file';

  @override
  String get importFromApp => 'Importa da un\'altra app';

  @override
  String get importUnknownFormat => 'Quel file non è un export di Hevy, Strong o FitNotes';

  @override
  String get importZipNoWeights => 'Quello zip non contiene file di peso';

  @override
  String importWeights(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n pesate importate',
      one: '$n pesata importata',
    );
    return '$_temp0';
  }

  @override
  String get importReadFailed => 'Impossibile leggere quel file';

  @override
  String get importUnitTitle => 'In che unità è quel file?';

  @override
  String get importUnitBody => 'Questo export non dice in che unità sono i pesi.';

  @override
  String get importNothing => 'Niente di nuovo da importare';

  @override
  String importDone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessioni importate',
      one: '$n sessione importata',
    );
    return '$_temp0';
  }

  @override
  String get aboutGymmane => 'Su Jesselicious';

  @override
  String get yourProfile => 'IL TUO PROFILO';

  @override
  String get profileSelf => 'Tu';

  @override
  String get autofills => 'Compila in automatico le calcolatrici';

  @override
  String get onbUnitsWhy => 'Per pesi, misure e distanze. Puoi cambiarlo quando vuoi nelle Impostazioni.';

  @override
  String get nameLabel => 'NOME';

  @override
  String get genderLabel => 'GENERE';

  @override
  String get macroProtein => 'PROTEINE';

  @override
  String get macroCarbs => 'CARBOIDRATI';

  @override
  String get macroFat => 'GRASSI';

  @override
  String get male => 'Uomo';

  @override
  String get female => 'Donna';

  @override
  String get ageLabel => 'ETÀ';

  @override
  String get heightLabel => 'ALTEZZA';

  @override
  String get weightLabel => 'PESO';

  @override
  String get weeklyGoal => 'OBIETTIVO SETTIMANALE';

  @override
  String get activityLabel => 'ATTIVITÀ';

  @override
  String get addPhoto => 'Aggiungi foto';

  @override
  String get removePhoto => 'Rimuovi foto';

  @override
  String get takePhoto => 'Scatta una foto';

  @override
  String get chooseGallery => 'Scegli dalla galleria';

  @override
  String get backupImported => 'Backup importato';

  @override
  String get backupFailed => 'Impossibile leggere quel backup';

  @override
  String get nothingToExport => 'Niente da esportare: registra prima una sessione';

  @override
  String calculatorsCount(int n) {
    return '$n calcolatrici per il tuo allenamento';
  }

  @override
  String get result => 'RISULTATO';

  @override
  String get weightLifted => 'PESO SOLLEVATO';

  @override
  String get repsPerformed => 'RIPETIZIONI FATTE';

  @override
  String get neck => 'COLLO';

  @override
  String get waist => 'VITA';

  @override
  String get hip => 'FIANCHI (donne)';

  @override
  String get targetWeight => 'PESO OBIETTIVO';

  @override
  String get workingWeight => 'PESO DI LAVORO';

  @override
  String get activityLevel => 'LIVELLO DI ATTIVITÀ';

  @override
  String get barWeight => 'PESO DEL BILANCIERE';

  @override
  String get perSide => 'PER LATO';

  @override
  String get justTheBar => 'Solo il bilanciere.';

  @override
  String perSideCount(int n) {
    return '× $n per lato';
  }

  @override
  String get toolNameRm => 'Massimale';

  @override
  String get toolNameBmi => 'BMI';

  @override
  String get toolNameCal => 'Calorie';

  @override
  String get toolNameBf => 'Massa grassa';

  @override
  String get toolNamePlate => 'Dischi';

  @override
  String get toolNameWarmup => 'Riscaldamento';

  @override
  String get toolTitleRm => 'Calcolatrice massimale';

  @override
  String get toolTitleBmi => 'Calcolatrice BMI';

  @override
  String get toolTitleCal => 'Calorie e macro';

  @override
  String get toolTitleBf => '% di massa grassa';

  @override
  String get toolTitlePlate => 'Calcolatrice dischi';

  @override
  String get toolTitleWarmup => 'Serie di riscaldamento';

  @override
  String get toolHintRm => 'Massimale stimato a 1 ripetizione (formula di Epley)';

  @override
  String get toolHintCal => 'Mantenimento giornaliero stimato';

  @override
  String get toolHintBf => 'Stima col metodo US Navy';

  @override
  String get toolHintPlate => 'Peso totale del bilanciere';

  @override
  String get toolHintWarmup => 'Peso di lavoro obiettivo';

  @override
  String get toolDescRm => 'Massimale stimato a una ripetizione';

  @override
  String get toolDescBmi => 'Indice di massa corporea';

  @override
  String get toolDescCal => 'Calorie e macro';

  @override
  String get toolDescBf => 'Percentuale di massa grassa';

  @override
  String get toolDescPlate => 'Quali dischi caricare sul bilanciere';

  @override
  String get toolDescWarmup => 'Serie di avvicinamento';

  @override
  String get bmiUnderweight => 'Sottopeso';

  @override
  String get bmiNormal => 'Normale';

  @override
  String get bmiOverweight => 'Sovrappeso';

  @override
  String get bmiObese => 'Obeso';

  @override
  String get actSedentary => 'Sedentario';

  @override
  String get actLight => 'Leggero';

  @override
  String get actActive => 'Attivo';

  @override
  String get actModerate => 'Moderato';

  @override
  String get muscleChest => 'Petto';

  @override
  String get muscleBack => 'Schiena';

  @override
  String get muscleLowerBack => 'Lombari';

  @override
  String get muscleShoulders => 'Spalle';

  @override
  String get muscleBiceps => 'Bicipiti';

  @override
  String get muscleTriceps => 'Tricipiti';

  @override
  String get muscleForearm => 'Avambraccio';

  @override
  String get muscleTrapezius => 'Trapezio';

  @override
  String get muscleAbdomen => 'Addome';

  @override
  String get muscleObliques => 'Obliqui';

  @override
  String get muscleQuads => 'Quadricipiti';

  @override
  String get muscleHamstrings => 'Femorali';

  @override
  String get muscleGlutes => 'Glutei';

  @override
  String get muscleCalves => 'Polpacci';

  @override
  String get mgChest => 'Petto';

  @override
  String get mgBack => 'Schiena';

  @override
  String get mgLegs => 'Gambe';

  @override
  String get mgShoulders => 'Spalle';

  @override
  String get mgArms => 'Braccia';

  @override
  String get mgCore => 'Core';

  @override
  String get equipBarbell => 'Bilanciere';

  @override
  String get equipDumbbell => 'Manubrio';

  @override
  String get equipCable => 'Cavo';

  @override
  String get equipMachine => 'Macchina';

  @override
  String get equipBodyweight => 'Corpo libero';

  @override
  String get equipWeighted => 'Zavorrato';

  @override
  String get equipBand => 'Elastico';

  @override
  String get equipKettlebell => 'Kettlebell';

  @override
  String get equipRings => 'Anelli';

  @override
  String get equipOther => 'Altro';

  @override
  String get diffBeginner => 'Principiante';

  @override
  String get diffAdvanced => 'Avanzato';

  @override
  String get diffIntermediate => 'Intermedio';

  @override
  String get about => 'INFO';

  @override
  String version(String v) {
    return 'Versione $v';
  }

  @override
  String get aboutBlurb => 'Fatta da chi si allena, per chi si allena.';

  @override
  String get freeForever => 'Free and ad-free';

  @override
  String get freeForeverWhy => 'No subscription, ads, or paywall in the current app.';

  @override
  String get fullyOffline => 'Offline-ready';

  @override
  String get fullyOfflineWhy =>
      'Core training features work without a connection. Connected services and integrations are optional, off until you enable them, and must explain what data they send.';

  @override
  String get yoursToTake => 'I tuoi dati sono tuoi';

  @override
  String get yoursToTakeWhy =>
      'Export a copy whenever you like, or delete your local data after confirming the action.';

  @override
  String get aboutMedicalDevice => 'Questo software non è un dispositivo medico.';

  @override
  String get aboutMedicalDeviceWhy =>
      'Tracciamento, stime ed evidenze sono informativi e non diagnosticano, trattano o prevengono alcuna condizione.';

  @override
  String get whatsInside => 'COSA C\'È DENTRO';

  @override
  String exercisesInside(int n) {
    return '$n esercizi';
  }

  @override
  String get exercisesInsideWhy => 'Ognuno con animazione e istruzioni passo passo.';

  @override
  String get calculatorsInside => '10 calcolatrici';

  @override
  String get calculatorsInsideWhy =>
      'Massimale, dischi, BMI, calorie, massa grassa, FFMI, riscaldamento, carico da RPE e punteggi di forza DOTS e Wilks, tutte con formule pubblicate.';

  @override
  String get mathInside => 'Conti onesti';

  @override
  String get mathInsideWhy => 'Volume, record e serie vengono dalle tue serie. Qui niente è decorazione.';

  @override
  String get streakCaps => 'SERIE';

  @override
  String daysUnit(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'giorni', one: 'giorno');
    return '$_temp0';
  }

  @override
  String get reset => 'AZZERA';

  @override
  String get welcomeKicker => 'BENVENUTO IN';

  @override
  String get welcomeBlurb =>
      'Core training features work offline with no account. Connected tools are optional; you choose when to enable them and can use manual entry when you do not want a network connection.';

  @override
  String get welcomeStart => 'INIZIA';

  @override
  String onbStep(int i, int n) {
    return 'PASSO $i DI $n';
  }

  @override
  String get onbNameTitle => 'Come ti chiami?';

  @override
  String get onbNameHint => 'Il tuo nome';

  @override
  String get onbPhotoAdd => 'Aggiungi una foto';

  @override
  String get onbPhotoChange => 'Cambia foto';

  @override
  String get onbPhotoTitle => 'Dai un volto al tuo profilo';

  @override
  String get onbPhotoWhy =>
      'Optional. It is stored on this device and is included only when you choose to export, back up, or share it.';

  @override
  String get onbPhotoLater => 'PIÙ TARDI';

  @override
  String get onbNameWhy =>
      'Used locally to greet you. It is included only when you choose to export, back up, or share your data.';

  @override
  String get onbBodyTitle => 'Qualche numero';

  @override
  String get onbBodyWhy => 'Alimentano le calcolatrici. Puoi cambiarli quando vuoi in Impostazioni.';

  @override
  String get onbGoalTitle => 'Quanto ti alleni?';

  @override
  String get onbGoalWhy => 'Imposta l\'anello dell\'obiettivo settimanale. Sii onesto, non ambizioso.';

  @override
  String perWeek(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sessioni a settimana',
      one: '$n sessione a settimana',
    );
    return '$_temp0';
  }

  @override
  String get onbUnitsTitle => 'Chili o libbre?';

  @override
  String get next => 'AVANTI';

  @override
  String get back => 'INDIETRO';

  @override
  String get skip2 => 'Salta';

  @override
  String get madeWithLoveBy => 'FATTO CON AMORE DA';

  @override
  String get sourceCode => 'CODICE SORGENTE';

  @override
  String get suggested => 'SUGGERITI';

  @override
  String get results => 'RISULTATI';

  @override
  String get noMatches => 'Nessun esercizio corrisponde alla ricerca.';

  @override
  String get tapToEdit => 'Tocca la matita per correggere una voce, o il cestino per rimuoverla.';

  @override
  String get editEntry => 'Modifica';

  @override
  String get editEntryHint => 'Correggi ripetizioni o peso di una serie.';

  @override
  String get removeSet => 'Rimuovi serie';

  @override
  String get continueWorkout => 'CONTINUA';

  @override
  String get continueWorkoutBody =>
      'L\'allenamento torna in corso, con le serie già spuntate. Finitolo di nuovo, viene salvato nel giorno originale.';

  @override
  String get addBodyWidget => 'Aggiungi widget mappa muscolare';

  @override
  String get repsOnly => 'Solo ripetizioni';

  @override
  String get repsOnlyHint => 'Registra questo esercizio senza peso.';

  @override
  String get eachSide => 'Ogni lato';

  @override
  String get eachSideHint => 'Il timer parte una volta per lato e il recupero inizia dopo entrambi.';

  @override
  String get useDefaultArt => 'Torna all\'immagine predefinita';

  @override
  String get exerciseArtwork => 'Illustrazioni degli esercizi';

  @override
  String get exerciseArtworkHint =>
      'Tutte le illustrazioni sono incluse nell\'app. Per le corrispondenze mancanti o non verificate viene usata l\'immagine originale. La riduzione delle animazioni segue l\'impostazione delle prestazioni.';

  @override
  String get imageMissing => 'Immagine mancante';

  @override
  String daysShort(int n) {
    return '${n}g';
  }

  @override
  String get focusCard => 'Il focus di oggi';

  @override
  String get autoAdvance => 'Passa al prossimo da solo';

  @override
  String get keepScreenOn => 'Tieni lo schermo acceso durante l\'allenamento';

  @override
  String get lockWorkout => 'Blocca lo schermo';

  @override
  String get unlockWorkout => 'Sblocca';

  @override
  String get holdToUnlock => 'Tieni premuto per sbloccare';

  @override
  String get liveChannel => 'Allenamento in corso';

  @override
  String get liveChannelWhy => 'Mostra esercizio, serie e recupero mentre ti alleni';

  @override
  String liveSet(int n, int total) {
    return 'Serie $n di $total';
  }

  @override
  String get liveResting => 'Recupero';

  @override
  String get liveAllDone => 'Serie completate';

  @override
  String get autoAdvanceHint => 'Passa al successivo dopo l\'ultima serie';

  @override
  String get placePlates => 'Dischi e bilanciere';

  @override
  String get platesAll => 'Tutto disponibile';

  @override
  String platesOwned(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n misure', one: '$n misura');
    return '$_temp0';
  }

  @override
  String get platePairs => 'COPPIE';

  @override
  String plateAchievable(String w) {
    return 'Il più vicino che puoi caricare: $w';
  }

  @override
  String get autoWarmup => 'Inizia con il riscaldamento';

  @override
  String get autoWarmupHint => 'Aggiunge le serie di riscaldamento all\'apertura dell\'allenamento.';

  @override
  String get trainReminder => 'Promemoria per allenarti';

  @override
  String get trainReminderHint => 'Un avviso a quest\'ora, solo nei giorni in cui hai una scheda.';

  @override
  String get reminderExactTime => 'Ora esatta';

  @override
  String get toastSoundSetting => 'Suono degli avvisi';

  @override
  String get toastSoundHint => 'Un suono leggero a ogni avviso';

  @override
  String get notifTrainChannel => 'Promemoria per allenarti';

  @override
  String get notifTrainChannelWhy => 'Una spinta ad allenarti nei giorni che hai pianificato.';

  @override
  String get notifTrainTitle => 'È ora di allenarsi';

  @override
  String get notifTrainBody => 'La tua scheda ti aspetta.';

  @override
  String get planIntro => 'Creami una scheda di allenamento usando solo gli esercizi di questa lista.';

  @override
  String get planFormat => 'Rispondi solo con JSON, in questo formato:';

  @override
  String get planNothing => 'Nessun esercizio di quel file è nella tua libreria';

  @override
  String get planFailed => 'Quel file non è una scheda che si possa leggere';

  @override
  String get routineGroup => 'Gruppo';

  @override
  String get newGroup => 'Nuovo gruppo';

  @override
  String get noGroup => 'Senza gruppo';

  @override
  String get groupNameHint => 'Push / Pull / Gambe, 5×5…';

  @override
  String get filters => 'Filtri';

  @override
  String get setsPlannedHint => 'Scegli quante serie vuoi di ognuno. L\'allenamento si apre già con quelle.';

  @override
  String get nextTime => 'PROSSIMA';

  @override
  String get nextHold => 'stesso peso finché non completi tutte le ripetizioni';

  @override
  String get bgPhoto => 'La tua foto';

  @override
  String get bgPhotoPick => 'Scegli una foto';

  @override
  String get bgPhotoChange => 'Cambia la foto';

  @override
  String get bgPhotoRemove => 'Togli la foto';

  @override
  String get bgDim => 'QUANTO SCURA';

  @override
  String get dimSoft => 'Leggera';

  @override
  String get dimMedium => 'Media';

  @override
  String get dimStrong => 'Forte';

  @override
  String get bgPhotoHint => 'Sta dietro a tutto, scurita perché l\'app resti leggibile.';

  @override
  String get reminderSmart => 'Intelligente';

  @override
  String get reminderFixed => 'Ora fissa';

  @override
  String get reminderSmartHint =>
      'Usa i giorni e l\'ora in cui ti alleni davvero, e sta zitto se quel giorno ti sei già allenato.';

  @override
  String get reminderSmartEmpty => 'Registra ancora qualche allenamento e imparerà i tuoi giorni.';

  @override
  String habitFocus(String day) {
    return 'quello che fai di solito il $day';
  }

  @override
  String get duplicateRoutine => 'Duplica la scheda';

  @override
  String copySuffix(String name) {
    return '$name (copia)';
  }

  @override
  String get saveAsRoutine => 'SALVA COME SCHEDA';

  @override
  String get savedAsRoutine => 'Salvata come scheda';

  @override
  String get templates => 'Schede già pronte';

  @override
  String get templatesHint =>
      'Programmi classici, montati con la tua libreria. Dopo puoi cambiare quello che vuoi.';

  @override
  String templateAdded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n schede aggiunte',
      one: '$n scheda aggiunta',
    );
    return '$_temp0';
  }

  @override
  String get tplFullbody => 'Tre giorni a settimana di corpo intero. Quello da cui si parte.';

  @override
  String get tplPpl => 'Spinta, tirata e gambe. Tre o sei giorni a settimana.';

  @override
  String get tplArnold => 'Petto e schiena, spalle e braccia, gambe. Il classico split di sei giorni.';

  @override
  String get tplUpperlower => 'Parte alta e parte bassa, quattro giorni a settimana.';

  @override
  String get tplStronglifts => 'Due allenamenti, cinque serie da cinque, alternati.';

  @override
  String get tplStartingstrength => 'Squat a ogni seduta, due allenamenti che si alternano.';

  @override
  String get tplHome => 'Nient\'altro che una barra a cui appendersi e il pavimento.';

  @override
  String dayCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n giorni', one: '$n giorno');
    return '$_temp0';
  }

  @override
  String get logRpe => 'Segna lo sforzo (RPE)';

  @override
  String get rpeHint => '10 è non farne un\'altra; 8, che te ne avanzavano due.';

  @override
  String get superset => 'Superserie';

  @override
  String get supersetLink => 'Concatena con il prossimo';

  @override
  String get supersetUnlink => 'Separa dal prossimo';

  @override
  String get supersetHint => 'Nessun riposo tra gli esercizi concatenati: passi dritto al prossimo.';

  @override
  String get jumpSet => 'Jump set';

  @override
  String get jumpSetHint => 'Riposi anche dopo ogni esercizio concatenato, poi passi al prossimo.';

  @override
  String get jumpSetLink => 'Rendilo un jump set';

  @override
  String get aiRoutine => 'Scheda con l\'IA';

  @override
  String get aiIntro =>
      'Connected AI is always opt-in. In this copy-and-paste flow, Jesselicious sends nothing: you choose what to paste into an assistant and what answer to bring back. Any future in-app connection will show exactly what it sends before you approve it.';

  @override
  String get byokPreviewTitle => 'Rivedi la richiesta';

  @override
  String get byokPreviewDisclosure =>
      'Questa richiesta esatta verrà inviata direttamente a Gemini solo se scegli Invia.';

  @override
  String get byokPreviewDataSummary => 'Riepilogo dei dati dell’app';

  @override
  String get byokPreviewSystemInstruction => 'Istruzione di sistema';

  @override
  String get byokPreviewUserContent => 'Contenuto utente';

  @override
  String get byokPreviewRequestDetails => 'Dettagli della richiesta';

  @override
  String get byokPreviewProvider => 'Provider';

  @override
  String get byokPreviewModel => 'Modello';

  @override
  String get byokPreviewEndpoint => 'Endpoint';

  @override
  String byokPreviewPromptBytes(int bytes) {
    return 'Testo del prompt · $bytes byte UTF-8';
  }

  @override
  String byokPreviewSerializedBytes(int bytes) {
    return 'Richiesta serializzata · $bytes byte';
  }

  @override
  String byokPreviewOutputTokens(int tokens) {
    return 'JSON · fino a $tokens token';
  }

  @override
  String get byokPreviewSizeNote =>
      'La dimensione serializzata include anche i dati immagine codificati per Gemini.';

  @override
  String byokPreviewAttachmentTitle(int index) {
    return 'Allegato $index';
  }

  @override
  String get byokPreviewImageUnavailable => 'Anteprima immagine non disponibile';

  @override
  String get byokPreviewSend => 'Invia a Gemini';

  @override
  String get byokSettingsModelHint => 'Inserisci l’ID esatto del modello selezionato';

  @override
  String byokSettingsProviderApiKey(String provider) {
    return 'Chiave API $provider';
  }

  @override
  String get byokSettingsKeyHint => 'Inserisci una chiave da salvare o sostituire';

  @override
  String get byokSettingsKeyNotice =>
      'Una chiave salvata non verrà più mostrata. Salvare la configurazione non attiva BYOK né contatta il provider selezionato.';

  @override
  String get byokSettingsConsent =>
      'Ho capito e accetto di inviare i dati approvati del flusso di lavoro direttamente al provider selezionato quando confermo una richiesta.';

  @override
  String byokSettingsUseProvider(String provider) {
    return 'Usa $provider per i flussi di lavoro IA supportati';
  }

  @override
  String get byokSettingsSave => 'Salva configurazione';

  @override
  String get byokSettingsRemoveTitle => 'Rimuovere la chiave salvata del provider IA?';

  @override
  String get byokSettingsRemoveBody =>
      'La chiave verrà eliminata da questo dispositivo. BYOK verrà disattivato.';

  @override
  String get byokSettingsRemoveKey => 'Rimuovi chiave salvata';

  @override
  String get byokSettingsRetryRemoval => 'Riprova la rimozione';

  @override
  String get byokSettingsTitle => 'AI provider';

  @override
  String byokSettingsInvalidModel(String provider) {
    return 'Enter a valid $provider model ID.';
  }

  @override
  String get byokSettingsStorageUnavailable =>
      'Secure storage is unavailable. The requested action could not be completed.';

  @override
  String get byokSettingsConfigSaved => 'Configuration saved. BYOK remains off until you enable it.';

  @override
  String get byokSettingsKeySaved => 'Key saved in secure storage. BYOK remains off until you enable it.';

  @override
  String get byokSettingsByokOff => 'BYOK is off. The saved key was not removed.';

  @override
  String get byokSettingsConsentNeeded => 'Review and accept the provider disclosure before enabling BYOK.';

  @override
  String get byokSettingsSaveBeforeEnable => 'Save the model configuration before enabling BYOK.';

  @override
  String byokSettingsKeyNeeded(String provider) {
    return 'Save an API key for $provider before enabling BYOK.';
  }

  @override
  String byokSettingsEnabled(String provider) {
    return '$provider is enabled for supported AI workflows.';
  }

  @override
  String get byokSettingsKeyRemoved => 'Saved API key removed.';

  @override
  String get byokSettingsRemovalFailed => 'Key removal failed. BYOK is off; retry removal.';

  @override
  String get byokSettingsResetRemovalFailed =>
      'App data was reset, but the saved provider key could not be removed.';

  @override
  String get byokSettingsTestConnection => 'Test connection';

  @override
  String byokSettingsKeyHelp(String provider) {
    return 'Create a $provider API key on its official site, then return here. Saving the key does not enable BYOK.';
  }

  @override
  String byokSettingsGetKey(String provider) {
    return 'Get $provider API key';
  }

  @override
  String get byokSettingsKeyHelpUnavailable =>
      'Could not open the provider key guide. Open the provider\'s official site in your browser.';

  @override
  String get byokTestDataCategory =>
      'Fixed test prompt only; no profile, workout, nutrition, notes, or image data is included. Uses your saved provider key; quota or cost may apply.';

  @override
  String get byokTestSend => 'Run connection test';

  @override
  String get byokTestSuccess => 'Connection test succeeded. BYOK settings were not changed.';

  @override
  String get byokTestFailed =>
      'Connection test failed or returned an unexpected response. Check the key and model.';

  @override
  String get byokRoutineGoal => 'Obiettivo';

  @override
  String get byokRoutineSessionLength => 'Durata della sessione (minuti)';

  @override
  String get byokRoutineConstraints => 'Vincoli facoltativi';

  @override
  String get byokRoutineReviewRequest => 'Rivedi la richiesta della routine';

  @override
  String get byokRoutineSending => 'Invio a Gemini…';

  @override
  String get byokRoutineUseCopyPaste => 'Usa invece copia e incolla';

  @override
  String get byokRoutineUseGemini => 'Usa Gemini';

  @override
  String get byokRoutineSendFailed =>
      'Impossibile creare la routine. Non è stato aggiunto nulla. Riprova o usa copia e incolla.';

  @override
  String get byokRoutineRequestTooLarge =>
      'La richiesta supera il limite di dimensione. Accorcia le note o usa copia e incolla.';

  @override
  String get byokRoutineNeedInputs => 'Inserisci un obiettivo e una durata da 1 a 240 minuti.';

  @override
  String get byokRoutineResponse => 'Risposta generata (rivedi prima di importare)';

  @override
  String get byokRoutineDataCategories =>
      'Età, altezza e peso del profilo; obiettivo settimanale; allenamenti recenti e serie migliori; palestra attuale ed esercizi disponibili; obiettivo, durata della sessione e vincoli facoltativi.';

  @override
  String get byokMealDataCategories =>
      'Contesto del pasto/giorno; obiettivi di calorie e macronutrienti; preferenze alimentari; note sul pasto; alimenti registrati oggi.';

  @override
  String get byokMealSendFailed =>
      'Impossibile creare la bozza del pasto. Non è stato aggiunto né salvato nulla. Riprova o usa copia e incolla.';

  @override
  String get byokMealRequestTooLarge =>
      'La richiesta del pasto è troppo grande per l’invio. Accorcia le note o usa copia e incolla.';

  @override
  String get byokFoodSourceHint =>
      'Inserisci il nome dell’alimento, il testo dell’etichetta nutrizionale o un URL; puoi anche aggiungere una foto.';

  @override
  String get byokFoodUrlNotFetched =>
      'Jesselicious non apre questo URL. Se lo invii, il testo dell’URL viene trasmesso direttamente a Gemini.';

  @override
  String get byokFoodDataCategories =>
      'Nome, testo dell’etichetta o URL inserito; facoltativamente una foto dell’alimento normalizzata e senza metadati.';

  @override
  String get byokFoodSendFailed =>
      'Impossibile creare i dati dell’alimento. Non è stato salvato nulla. Riprova o usa copia e incolla.';

  @override
  String get byokFoodRequestTooLarge =>
      'La richiesta sull’alimento è troppo grande. Accorcia il testo, scegli una foto più piccola o usa copia e incolla.';

  @override
  String aiMissing(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nomi non erano nella tua libreria',
      one: '1 nome non era nella tua libreria',
    );
    return '$_temp0';
  }

  @override
  String get importApps => 'Quali app legge';

  @override
  String get importOtherCsv => 'Qualsiasi altro CSV con data, esercizio, ripetizioni e peso';

  @override
  String get importAskApp => 'Ti serve un\'altra app? Chiedila';

  @override
  String get awardFirstStepName => 'Primo passo';

  @override
  String get awardFirstStepLine => 'Benvenuto in Jesselicious. Questa te la regala la casa.';

  @override
  String get awardFirstWorkoutName => 'Primo allenamento';

  @override
  String get awardFirstWorkoutLine => 'Il primo è registrato. Quello è il difficile.';

  @override
  String get awardFirstRoutineName => 'Prima scheda';

  @override
  String get awardFirstRoutineLine => 'Ora hai un piano a cui tornare.';

  @override
  String get awardFirstRecordName => 'Primo record';

  @override
  String get awardFirstRecordLine => 'Hai battuto il tuo massimo in un esercizio.';

  @override
  String get awardStreak3Name => 'Tre di fila';

  @override
  String get awardStreak3Line => 'Tre giorni di fila. È così che si comincia.';

  @override
  String get awardTonne1Name => 'Una tonnellata';

  @override
  String get awardTonne1Line => 'Mille chili sollevati tra tutte le tue serie.';

  @override
  String get awardSets100Name => 'Cento serie';

  @override
  String get awardSets100Line => 'Cento serie completate, una alla volta.';

  @override
  String get awardHours10Name => 'Dieci ore';

  @override
  String get awardHours10Line => 'Dieci ore di allenamento sul cronometro.';

  @override
  String get awardWorkouts50Name => 'Cinquanta allenamenti';

  @override
  String get awardWorkouts50Line => 'Cinquanta sedute alle spalle.';

  @override
  String get awardHours50Name => 'Cinquanta ore';

  @override
  String get awardHours50Line => 'Cinquanta ore dentro la palestra.';

  @override
  String get awardsTitle => 'Medaglie';

  @override
  String get yearTitle => 'Il tuo anno';

  @override
  String get yearBestMonth => 'Mese migliore';

  @override
  String get yearMonths => 'mesi';

  @override
  String get awardSpinHint => 'Trascina la medaglia per girarla';

  @override
  String get awardUnlocked => 'Nuovo traguardo sbloccato';

  @override
  String get awardNice => 'Grande!';

  @override
  String get awardSaveImage => 'Salva l\'immagine';

  @override
  String get awardSaved => 'Salvata nella galleria';

  @override
  String get awardStreak7Name => 'Sette giorni';

  @override
  String get awardStreak7Line => 'Una settimana intera senza saltare un giorno.';

  @override
  String get awardStreak30Name => 'Trenta giorni';

  @override
  String get awardStreak30Line => 'Un mese di fila. Ormai è un\'abitudine.';

  @override
  String get awardWorkouts100Name => 'Cento allenamenti';

  @override
  String get awardWorkouts100Line => 'Cento sedute registrate dall\'inizio alla fine.';

  @override
  String get awardTonnes100Name => 'Cento tonnellate';

  @override
  String get awardTonnes100Line => 'Tutto quello che hai sollevato fa 100.000 kg.';

  @override
  String get awardSets1000Name => 'Mille serie';

  @override
  String get awardSets1000Line => 'Una serie alla volta, fino a mille.';

  @override
  String get profile => 'Profilo';

  @override
  String get editProfile => 'Modifica profilo';

  @override
  String get pickBadge => 'Distintivo';

  @override
  String get statWorkouts => 'Allenamenti';

  @override
  String get statTrained => 'Allenato';

  @override
  String get statSets => 'Serie';

  @override
  String get statLifted => 'Sollevato';

  @override
  String get statStreak => 'Streak';

  @override
  String get statDays => 'giorni';

  @override
  String get unitHours => 'h';

  @override
  String get unitDays => 'giorni';

  @override
  String get snapshots => 'Foto';

  @override
  String get snapNow => 'Scattane una';

  @override
  String get addCover => 'Metti una copertina';

  @override
  String get addTodayWidget => 'Oggi: fatto o no';

  @override
  String get photosCard => 'Le tue foto';

  @override
  String get handleLabel => 'Nome utente';

  @override
  String get setupTitle => 'Riempi questi e il resto della pagina si riempie da solo';

  @override
  String get setupHint =>
      'Ogni numero qui viene da quello che registri. Niente viene inviato da nessuna parte.';

  @override
  String get setupWorkout => 'Registra il tuo primo allenamento';

  @override
  String get setupWeight => 'Segna il tuo peso';

  @override
  String get setupMeasures => 'Prendi le tue misure';

  @override
  String get setupPhoto => 'Scatta la prima foto dei progressi';

  @override
  String get progressTitle => 'Progressi';

  @override
  String get tileVolume30 => 'Volume · 30g';

  @override
  String get tileAddWeight => 'Segnalo';

  @override
  String get heatToneTitle => 'Colore della mappa';

  @override
  String get heatToneHint => 'Cambia solo come vengono dipinti la griglia e il corpo.';

  @override
  String get thisWeekTitle => 'Questa settimana';

  @override
  String get momentsEmptyTitle => 'Qui non c\'è ancora niente';

  @override
  String get deletePhotoTitle => 'Cancellare questa foto?';

  @override
  String get deletePhotoBody => 'Sparisce per sempre.';

  @override
  String get awardsEarned => 'Conquistate';

  @override
  String get awardsLocked => 'Da conquistare';

  @override
  String get awardStreak100Name => 'Cento giorni';

  @override
  String get awardWorkouts10Name => 'Dieci allenamenti';

  @override
  String get awardWorkouts10Line => 'I primi dieci sono quelli che decidono.';

  @override
  String get awardWorkouts365Name => 'Trecentosessantacinque';

  @override
  String get awardWorkouts365Line => 'Un allenamento per ogni giorno dell\'anno, registrati uno a uno.';

  @override
  String get awardTonnes10Name => 'Dieci tonnellate';

  @override
  String get awardTonnes10Line => 'Diecimila chili ti sono passati per le mani.';

  @override
  String get awardHours100Name => 'Cento ore';

  @override
  String get awardHours100Line => 'Cento ore sotto il bilanciere, cronometro alla mano.';

  @override
  String awardWonOn(String date) {
    return 'Conquistata il $date';
  }

  @override
  String badgeName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'gold': 'Oro',
      'blue': 'Blu',
      'green': 'Verde',
      'other': 'Distintivo',
    });
    return '$_temp0';
  }

  @override
  String memberSince(String date) {
    return 'Dal $date';
  }

  @override
  String levelShort(int n) {
    return 'Livello $n';
  }

  @override
  String levelToNext(int n, int next) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n allenamenti al livello $next',
      one: '1 allenamento al livello $next',
    );
    return '$_temp0';
  }

  @override
  String heightCm(int n) {
    return '$n cm';
  }

  @override
  String heatToneName(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'ember': 'Brace',
      'green': 'Verde',
      'blue': 'Blu',
      'mono': 'Grigio',
      'other': 'Colore',
    });
    return '$_temp0';
  }

  @override
  String setsThisWeek(int n) {
    return '$n serie';
  }

  @override
  String weekOfGoal(int n, int goal) {
    return '$n di $goal questa settimana';
  }

  @override
  String momentCount(int n) {
    return '$n foto';
  }

  @override
  String photosSelected(int n) {
    return '$n selezionate';
  }

  @override
  String deletePhotosTitle(int n) {
    return 'Eliminare $n foto?';
  }

  @override
  String get momentsEmptyHint =>
      'Fotografa la palestra, la lavagna, come hai caricato il bilanciere… quello che vuoi ricordare. Restano sul telefono e le vedi solo tu.';

  @override
  String get awardStreak100Line => 'Cento giorni di fila. Quella non è più motivazione, quello sei tu.';

  @override
  String get coverLabel => 'COPERTINA';

  @override
  String get removeCover => 'Togli la copertina';

  @override
  String get startTitle => 'Inizia l\'allenamento';

  @override
  String get logTitle => 'Segna un allenamento';

  @override
  String get logHint => 'Senza cronometro: riempi solo quello che hai fatto.';

  @override
  String get orStartFrom => 'Oppure parti da';

  @override
  String get pickExercisesOption => 'Scegli gli esercizi';

  @override
  String get chooseFocusOption => 'Scegli per muscoli';

  @override
  String get plannedRoutine => 'PREVISTA';

  @override
  String get logWorkoutAction => 'SEGNA UN ALLENAMENTO';

  @override
  String get logging => 'SEGNANDO';

  @override
  String get placesLabel => 'I miei posti';

  @override
  String get undo => 'Annulla';

  @override
  String get deleteSet => 'Elimina serie';

  @override
  String get setDeleted => 'Serie eliminata';

  @override
  String get removeWarmup => 'Togli riscaldamento';

  @override
  String get addWeightAction => 'Aggiungi peso';

  @override
  String get workoutOverview => 'Questo allenamento';

  @override
  String get allExercisesShort => 'Tutti';

  @override
  String setsDoneOf(int done, int total) {
    return '$done/$total serie';
  }

  @override
  String get nowLabel => 'Ora';

  @override
  String get deleteWorkout => 'Elimina allenamento';

  @override
  String get deleteWorkoutBody => 'Questo allenamento e tutte le sue serie verranno tolti dallo storico.';

  @override
  String get themeAuto => 'Auto';

  @override
  String get themeAutoHint => 'Segue il telefono';

  @override
  String get demoSizeTitle => 'Demo dell\'esercizio in allenamento';

  @override
  String get demoLarge => 'Grande';

  @override
  String get demoSmall => 'Piccola';

  @override
  String get demoOff => 'Nascosta';

  @override
  String get demoLoopTitle => 'Animazione della demo';

  @override
  String get demoLoopAlways => 'In loop';

  @override
  String get demoLoopShort => '10 secondi';

  @override
  String get demoLoopHint =>
      'Si muove per circa 10 secondi e si ferma sulla posizione iniziale. Tocca la demo per rivederla.';

  @override
  String get alarmStyleTitle => 'A fine recupero';

  @override
  String get alarmStyleLoud => 'Suona sempre';

  @override
  String get alarmStyleQuiet => 'Rispetta il silenzioso';

  @override
  String get alarmStyleVibrate => 'Solo vibrazione';

  @override
  String get alarmStyleHint =>
      '«Suona sempre» usa il volume della sveglia, anche in silenzioso. «Rispetta il silenzioso» usa quello delle notifiche e, se il telefono è muto, vibra soltanto.';

  @override
  String get suggestedPicks => 'Suggeriti per te';

  @override
  String get moreOptions => 'Altre opzioni';

  @override
  String get suggestInWorkouts => 'Suggerisci negli allenamenti rapidi';

  @override
  String get suggestInWorkoutsHint =>
      'Se lo spegni, non comparirà tra le proposte. Potrai sempre aggiungerlo a mano.';

  @override
  String get onbPlaceTitle => 'Dove ti alleni?';

  @override
  String get onbPlaceWhy =>
      'Segna tutti i posti dove ti alleni. Ti proporremo solo quello che puoi fare in ognuno.';

  @override
  String get onbPlaceGear => 'Cosa hai lì?';

  @override
  String distanceCol(String unit) {
    return 'DISTANZA ($unit)';
  }

  @override
  String get timeCol => 'TEMPO';

  @override
  String get timePerSideCol => 'TEMPO / LATO';

  @override
  String get timeMinutesTitle => 'Tempo (minuti)';

  @override
  String get timeSecondsTitle => 'Tempo (secondi)';

  @override
  String distanceTitle(String unit) {
    return 'Distanza ($unit)';
  }

  @override
  String get holdLabel => 'Tieni';

  @override
  String get stopLabel => 'Stop';

  @override
  String startHold(String time) {
    return 'Inizia · $time';
  }

  @override
  String get exerciseTypeLabel => 'Si registra per';

  @override
  String get typeReps => 'Ripetizioni e peso';

  @override
  String get typeTime => 'Tempo';

  @override
  String get typeCardio => 'Distanza e tempo';

  @override
  String get exerciseTypeHint =>
      'Il cardio, come correre o nuotare, registra distanza e tempo. Le tenute, come il plank, solo il tempo.';

  @override
  String get howToLabel => 'Come si fa (facoltativo)';

  @override
  String get howToHint => 'Un passaggio per riga';

  @override
  String get editExercise => 'Modifica esercizio';

  @override
  String get saveChanges => 'Salva modifiche';

  @override
  String get noStepsYet => 'Ancora nessun passaggio. Scrivi i tuoi per ricordare come lo esegui.';

  @override
  String get addSteps => 'Scrivi i passaggi';

  @override
  String get setTypeRestPause => 'Rest-pause';

  @override
  String get setTypeNormalInfo => 'Una serie normale. Conta per il volume e i record.';

  @override
  String get setTypeWarmupInfo => 'Serie leggere per scaldarsi. Non contano per il volume né per i record.';

  @override
  String get setTypeDropInfo => 'Subito dopo una serie, riduci il peso e continua senza riposare.';

  @override
  String get setTypeFailureInfo =>
      'Continua finché non riesci a fare un\'altra ripetizione pulita. Segna quelle fatte davvero.';

  @override
  String get setTypeRestPauseInfo =>
      'Riposa da 10 a 20 secondi dopo la serie, poi strappa qualche ripetizione in più.';

  @override
  String get planFormatNotes =>
      'Usa i nomi degli esercizi esattamente come nella lista. \"sets\", \"reps\" (un numero o un intervallo come \"8-12\"), \"weight\" (nell\'unità indicata), \"rest\" in secondi e \"days\" sono facoltativi. Per gli esercizi segnati cardio o a tempo nella lista, usa \"time\" (secondi, o come \"30:00\") e \"distance\" (in km) al posto di \"reps\"; per dare a ogni serie i suoi valori, elencale in \"plan\", una voce per serie con le sue \"reps\" e il suo \"weight\". \"type\" indica il tipo di serie: \"warmup\", \"drop\", \"failure\", \"restpause\" o \"cluster\"; sull\'esercizio vale per tutte le sue serie di lavoro, dentro \"plan\" solo per quella serie. \"superset\": true collega un esercizio al successivo, \"jumpset\": true fa lo stesso con un riposo in mezzo. Per più settimane, raggruppa le routine dentro \"weeks\" come nel secondo esempio.';

  @override
  String get planSets => 'Pianifica le serie';

  @override
  String get planSetsHint =>
      'Scegli tipo, ripetizioni e peso di ogni serie. Lascia il peso su Auto per partire dall\'ultima sessione.';

  @override
  String get planHintReps =>
      'Scegli il tipo e le ripetizioni di ogni serie. Auto parte dalla tua ultima sessione.';

  @override
  String get planHintTime => 'Scegli il tipo e il tempo di ogni serie. Auto parte dalla tua ultima sessione.';

  @override
  String get planHintTimeWeight =>
      'Scegli il tipo, il tempo e il peso di ogni serie. Auto parte dalla tua ultima sessione.';

  @override
  String get planHintCardio =>
      'Scegli la distanza e il tempo di ogni serie. Auto parte dalla tua ultima sessione.';

  @override
  String get timeOnly => 'Solo tempo';

  @override
  String get autoValue => 'Auto';

  @override
  String get clearPlan => 'Rimuovi il piano';

  @override
  String get shareRoutine => 'Condividi routine';

  @override
  String get shareWeek => 'Condividi la mia settimana';

  @override
  String get shareWeekHint => 'Tutte le tue routine e il giorno di ciascuna.';

  @override
  String shareMessage(String name) {
    return '$name: apri il file con Jesselicious per aggiungerlo.';
  }

  @override
  String get importRoutines => 'Importa routine';

  @override
  String get importPasteHint =>
      'Incolla qui una routine: una condivisa da Jesselicious, la risposta di un\'IA, JSON o CSV.';

  @override
  String get pasteAction => 'Incolla';

  @override
  String routineCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n routine', one: '1 routine');
    return '$_temp0';
  }

  @override
  String get useTheirSchedule => 'Usa anche il suo piano settimanale';

  @override
  String get useTheirScheduleHint =>
      'I giorni che porta sostituiscono quello che hai pianificato in quei giorni.';

  @override
  String get addToMyRoutines => 'Aggiungi alle mie routine';

  @override
  String routinesAdded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n routine aggiunte',
      one: '1 routine aggiunta',
    );
    return '$_temp0';
  }

  @override
  String get nothingToImport => 'Qui non c\'è niente che Jesselicious possa importare';

  @override
  String get aiStepCopy =>
      'Copia la richiesta. Contiene la tua lista di esercizi e il formato che Jesselicious legge.';

  @override
  String get aiStepAsk =>
      'Incollala in una IA qualsiasi e di\' cosa vuoi: giorni a settimana, obiettivo, quante settimane.';

  @override
  String get aiStepPaste => 'Incolla qui sotto la risposta e importala. Nessun file da creare.';

  @override
  String get copyForAi => 'Copia per l\'IA';

  @override
  String get copiedDone => 'Copiato';

  @override
  String get aiPasteHint => 'Incolla qui la risposta dell\'IA';

  @override
  String get importAction => 'Importa';

  @override
  String get showFormat => 'Vedi il formato';

  @override
  String get shareAsFile => 'Condividi come file';

  @override
  String get recoveryTab => 'Recupero';

  @override
  String recoveryOverall(int pct) {
    return 'Corpo recuperato al $pct%';
  }

  @override
  String get recoveryAllFresh => 'È tutto recuperato. Buona giornata per allenare qualsiasi cosa.';

  @override
  String recoveryStill(String muscles) {
    return 'Ancora in recupero: $muscles';
  }

  @override
  String get recoveryTired => 'Affaticato';

  @override
  String get recoveryFresh => 'Fresco';

  @override
  String get recoveryHint =>
      'Tocca un muscolo per vedere quanto è recuperato. Le serie recenti pesano di più, e quelle più dure (per RPE) ancora di più.';

  @override
  String recoveryPct(int pct) {
    return '$pct% recuperato';
  }

  @override
  String readyInHours(int h) {
    return 'pronto tra ~$h h';
  }

  @override
  String get tplAbcd => 'Quattro giorni: petto e tricipiti, schiena e bicipiti, gambe, spalle e addome.';

  @override
  String get tplAbcde => 'Cinque giorni, un gruppo ciascuno: petto, schiena, gambe, spalle, braccia.';

  @override
  String get elapsedCaps => 'TRASCORSO';

  @override
  String get tapToChange => 'Tocca per cambiare';

  @override
  String get swipeToSkipHint => 'Scorri il timer di lato per saltare il recupero.';

  @override
  String get screenLocked => 'Schermo bloccato';

  @override
  String get lockedHint => 'Tieni premuta l\'impronta in alto per sbloccare';

  @override
  String get liveDoneSet => 'Serie fatta';

  @override
  String get liveSkipRest => 'Salta recupero';

  @override
  String get livePause => 'Pausa';

  @override
  String get liveResume => 'Riprendi';

  @override
  String get liveNext => 'Avanti';

  @override
  String liveUpNext(String name) {
    return 'Poi: $name';
  }

  @override
  String get stickerOpen => 'Condividi su una foto';

  @override
  String get stickerNoPhoto => 'Senza foto';

  @override
  String get stickerWorkout => 'Allenamento';

  @override
  String get stickerStreak => 'Serie';

  @override
  String get stickerDate => 'Data';

  @override
  String get stickerHint => 'Trascinalo per spostarlo, pizzica per ridimensionarlo o ruotarlo';

  @override
  String get stickerSaved => 'Salvata nella galleria';

  @override
  String get stickerWeek => 'Questa settimana';

  @override
  String get getReady => 'Preparati';

  @override
  String sideOfTwo(String n) {
    return 'Lato $n di 2';
  }

  @override
  String get switchSides => 'Cambia lato';

  @override
  String get stickerGallery => 'Galleria';

  @override
  String get stickerCamera => 'Fotocamera';

  @override
  String get shareIntroTitle => 'Condividi questa scheda';

  @override
  String get shareIntroBody =>
      'Mandala al partner, a un amico o alla famiglia. Riceveranno un piccolo file che si apre con Jesselicious e la aggiunge con un tocco, con serie e pesi.';

  @override
  String get removedFromRoutine => 'Tolto dalla scheda';

  @override
  String get radarTitle => 'Ultimi 30 giorni';

  @override
  String get radarHint => 'Guarda quali zone hanno bisogno di più lavoro';

  @override
  String get radarEmpty => 'Allenati qualche giorno per vedere il tuo equilibrio';

  @override
  String get radarBalanced => 'Finora c\'è un buon equilibrio';

  @override
  String radarFocus(String list) {
    return 'Serve di più: $list';
  }

  @override
  String get countdownReady => 'Preparati';

  @override
  String get countdownSkip => 'Tocca per iniziare subito';

  @override
  String get countdownSetting => 'Conto alla rovescia prima di iniziare';

  @override
  String get effortSetting => 'Annota lo sforzo';

  @override
  String get effortHint =>
      'RPE: 10 è non riuscire a farne un’altra; 8, che te ne restavano due. RIR conta le ripetizioni che ti restavano. Se la serie lo ha, l’1RM stimato usa la tabella RPE.';

  @override
  String get rirHint => '0 è non riuscire a farne un’altra; 2, che te ne restavano due.';

  @override
  String get addWeekWidget => 'Aggiungi widget della settimana';

  @override
  String get gamificationSetting => 'Medaglie e livelli';

  @override
  String repCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n rip.', one: '$n rip.');
    return '$_temp0';
  }

  @override
  String get prBestSet => 'Serie migliore';

  @override
  String get weekStartSetting => 'La settimana inizia di';

  @override
  String get stepOutOfWorkout => 'Metti in pausa ed esci';

  @override
  String get saveToRoutine => 'SALVA LE MODIFICHE NELLA SCHEDA';

  @override
  String get routineUpdated => 'Scheda aggiornata';

  @override
  String saveChangesTitle(String name) {
    return 'Salvare le modifiche in $name?';
  }

  @override
  String get saveChangesBody => 'La prossima volta che la avvii, la scheda avrà queste modifiche.';

  @override
  String get routineOrderChanged => 'Nuovo ordine degli esercizi';

  @override
  String get mineOnly => 'Creati da te';

  @override
  String createNamed(String name) {
    return 'Non c’è? Crea «$name»';
  }

  @override
  String get orStartWith => 'Oppure inizia con';

  @override
  String get warmupFocus => 'Riscaldamento';

  @override
  String get warmupFocusHint => 'Mobilità e attivazione, con o senza attrezzi';

  @override
  String get cardioFocus => 'Cardio';

  @override
  String get cardioFocusHint => 'Corsa, bici, vogatore o corda, per distanza e tempo';

  @override
  String get homeRecommended => 'Consigliati nella home';

  @override
  String get homeRoutines => 'Routine nella home';

  @override
  String get homeRoutinesHint => 'L\'ultima fatta per prima';

  @override
  String get homeWeekStats => 'Questa settimana nella home';

  @override
  String get homeWeekStatsHint => 'Volume, serie e record della settimana';

  @override
  String get stepsSetting => 'Passi da Health Connect';

  @override
  String get stepsSettingHint => 'I passi di oggi in Home';

  @override
  String get stepsToday => 'Passi oggi';

  @override
  String stepsOfGoal(String goal) {
    return 'su $goal';
  }

  @override
  String stepsTodayCount(String count) {
    return '$count passi oggi';
  }

  @override
  String get stepsGoal => 'Obiettivo di passi giornaliero';

  @override
  String get stepsNoAccess => 'Nessun accesso ai tuoi passi';

  @override
  String get stepsGrant => 'Tocca per consentirlo in Health Connect';

  @override
  String get stepsInfoRead =>
      'Legge solo il numero di passi. Non legge nient’altro e non scrive mai in Health Connect.';

  @override
  String get stepsInfoLocal =>
      'The steps feature stores its data on this device and does not send it. Other optional features can use the internet when you enable them.';

  @override
  String get stepsInfoOff => 'Puoi disattivarlo quando vuoi, nelle Impostazioni o in Health Connect.';

  @override
  String get stepsManage => 'Gestisci autorizzazione';

  @override
  String get routineDoneToday => 'Fatto per oggi · ottimo lavoro';

  @override
  String get trainAgain => 'Allenati ancora';

  @override
  String lastDoneAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni fa',
      one: 'Fatta ieri',
      zero: 'Fatta oggi',
    );
    return '$_temp0';
  }

  @override
  String get archivedFilter => 'Archiviati';

  @override
  String get archiveExercise => 'Archivia esercizio';

  @override
  String get restoreExercise => 'Ripristina';

  @override
  String get archivedToast => 'Esercizio archiviato';

  @override
  String get archivedToastHint => 'Lo trovi in Esercizi › Archiviati';

  @override
  String get archivedBanner => 'Archiviato. Non compare in elenchi e suggerimenti; lo storico resta.';

  @override
  String get videoMarksHint =>
      'Metti in pausa su un passo e tocca la puntina per saltarci la prossima volta.';

  @override
  String get videoMarkHere => 'Segna qui questo passo';

  @override
  String get sectionGeneral => 'Generale';

  @override
  String get sectionTraining => 'Allenamento';

  @override
  String get sectionAlerts => 'Promemoria e allarme';

  @override
  String get sectionHome => 'Home';

  @override
  String get sectionWidgets => 'Widget';

  @override
  String get sectionData => 'Dati e backup';

  @override
  String get multiPlanSetting => 'Più schede al giorno';

  @override
  String get multiPlanHint => 'Tocca ogni scheda di questo giorno. Seguono l’ordine in cui le aggiungi.';

  @override
  String routineOfDay(int n, int total) {
    return '$n di $total oggi';
  }

  @override
  String get nextToday => 'Prossima oggi';

  @override
  String get planAboutMe => 'Su di me:';

  @override
  String planBody(String gender, int age, String height, String weight, Object sex) {
    return '$gender, $age anni, $height di altezza, $weight.';
  }

  @override
  String planDays(int n) {
    return 'Voglio allenarmi $n giorni a settimana.';
  }

  @override
  String get planNoHistory =>
      'Nessun allenamento registrato: trattami da principiante e resta prudente con volume e carichi.';

  @override
  String planHistory(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n allenamenti negli ultimi 30 giorni.',
      one: '1 allenamento negli ultimi 30 giorni.',
    );
    return '$_temp0';
  }

  @override
  String get planBestLifts => 'Migliori serie recenti';

  @override
  String get planAskFirst =>
      'Se non conosci il mio obiettivo (forza, massa, dimagrimento o forma generale) o quanto può durare una sessione, chiedimelo prima con un breve messaggio. Poi rispondi solo in JSON.';

  @override
  String get backToTop => 'Torna su';

  @override
  String get deleteExerciseTitle => 'Eliminare questo esercizio?';

  @override
  String deleteExerciseBody(String name) {
    return '«$name» verrà tolto dalla libreria e dalle schede. Le serie passate restano.';
  }

  @override
  String get exportForStravaHint =>
      'Caricalo dal browser su strava.com/upload/select (l’app di Strava non importa file). Compare come allenamento con i pesi, con le tue serie.';

  @override
  String get manualStartTime => 'Ora di inizio';

  @override
  String get manualDuration => 'Durata';

  @override
  String get manualDurationUnset => 'Aggiungi durata';

  @override
  String get stravaRow => 'Esporta su Strava (beta)';

  @override
  String get stravaBeta => 'BETA';

  @override
  String get stravaIntro =>
      'Scegli un allenamento da portare su Strava. Ottieni un file .fit: caricalo dal browser su strava.com/upload/select e compare come allenamento con i pesi, con le tue serie.';

  @override
  String get stravaEmpty => 'Ancora nessun allenamento da esportare.';

  @override
  String get tapToPause => 'Tocca per mettere in pausa';

  @override
  String get holdPausedHint => 'In pausa · tocca per riprendere';

  @override
  String get finishHoldNow => 'Chiudi la serie ora';

  @override
  String get barWeightExercise => 'Peso del bilanciere o della slitta';

  @override
  String get barWeightHint => 'Usato dal calcolatore dei dischi';

  @override
  String get barWeightCustom => 'Personalizzato · tocca per azzerare';

  @override
  String get groupRename => 'Rinomina gruppo';

  @override
  String get groupUngroup => 'Togli il gruppo, tieni le routine';

  @override
  String get groupDeleteAll => 'Elimina gruppo e routine';

  @override
  String groupDeleteTitle(String name) {
    return 'Eliminare «$name»?';
  }

  @override
  String groupDeleteBody(String count) {
    return 'Verranno eliminate $count. Lo storico degli allenamenti resta.';
  }

  @override
  String get tplRr =>
      'Il classico di r/bodyweightfitness: tutto il corpo tre giorni a settimana. Passa al livello successivo quando diventa facile.';

  @override
  String get levelUpKicker => 'PROSSIMO PASSO';

  @override
  String levelUpBody(int reps, String name) {
    return '3×$reps su $name per due allenamenti di fila. Pronto per il passo successivo?';
  }

  @override
  String levelUpSwap(String routine) {
    return 'Sostituiscilo in $routine';
  }

  @override
  String get levelUpSee => 'Guarda come si fa';

  @override
  String get levelUpLater => 'Non ora';

  @override
  String get levelUpStay => 'Resto su questo';

  @override
  String levelUpSwapped(String name, String routine) {
    return '$name ora è in $routine';
  }

  @override
  String get levelUpStayed => 'Niente più suggerimenti di progressione per questo';

  @override
  String get levelHintsSetting => 'Suggerisci il passo successivo';

  @override
  String get heatmapLabelsSetting => 'Giorni e mesi sulla mappa attività';

  @override
  String get rmPercent => 'PERCENTUALE';

  @override
  String rmAtPercent(String pct) {
    return '$pct del tuo massimale';
  }

  @override
  String get copyWorkout => 'Copia come testo';

  @override
  String get goalSet => 'Imposta un obiettivo';

  @override
  String get goalTargetReps => 'RIPETIZIONI OBIETTIVO';

  @override
  String goalToGo(String value) {
    return 'Mancano $value';
  }

  @override
  String get goalReached => 'Obiettivo raggiunto';

  @override
  String goalDaysLeft(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Mancano $n giorni',
      one: 'Manca 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get goalOverdue => 'Data superata';

  @override
  String get goalDeadline => 'SCADENZA';

  @override
  String get goalNoDeadline => 'Nessuna scadenza';

  @override
  String get goalRemove => 'Rimuovi obiettivo';

  @override
  String get exerciseNameMissing => 'Dagli un nome';

  @override
  String get aliasesLabel => 'Altri nomi (facoltativo)';

  @override
  String get aliasesHint => 'Altri nomi, separati da virgole';

  @override
  String alsoCalled(String names) {
    return 'Anche: $names';
  }

  @override
  String get addToRoutine => 'Aggiungi a routine';

  @override
  String inRoutines(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In $n routine',
      one: 'In 1 routine',
      zero: 'Non è ancora in nessuna routine',
    );
    return '$_temp0';
  }

  @override
  String get alreadyInRoutine => 'Già presente';

  @override
  String get restInRoutine => 'Recupero in questa routine';

  @override
  String get restInRoutineHint => 'Lo stesso dell’esercizio';

  @override
  String get restInRoutineReset => 'Solo qui · tocca per togliere';

  @override
  String get swapExercise => 'Cambia esercizio';

  @override
  String get swapShort => 'Cambia';

  @override
  String swapHint(String name) {
    return 'Al posto di $name, solo oggi. Alla fine potrai tenerlo nella routine.';
  }

  @override
  String get swapKeepsDone => 'Le serie già fatte restano; il nuovo continua con quelle mancanti.';

  @override
  String swapSameMuscle(String muscle) {
    return 'Stesso muscolo · $muscle';
  }

  @override
  String get swapDoneBefore => 'Già fatto';

  @override
  String get multiPlanSettingHint => 'Più di una routine nello stesso giorno della settimana';

  @override
  String get levelHintsHint => 'Propone la versione più difficile';

  @override
  String get focusCardHint => 'La routine di oggi, in cima alla Home';

  @override
  String get gamificationHint => 'Medaglie, livello e festa';

  @override
  String get exerciseSettings => 'Impostazioni di questo esercizio';

  @override
  String get exerciseSettingsHint => 'Recupero, progressione, riscaldamento e altro';

  @override
  String get appIcon => 'Icona dell\'app';

  @override
  String get appIconHint => 'Come appare Jesselicious nella schermata Home';

  @override
  String get appIconColors => 'Colori';

  @override
  String get appIconDesigns => 'Design';

  @override
  String get appIconNote => 'La schermata Home può metterci qualche secondo a mostrare il cambio.';

  @override
  String get appIconDefault => 'Originale';

  @override
  String get appIconLight => 'Chiaro';

  @override
  String get appIconSand => 'Sabbia';

  @override
  String get appIconGraphite => 'Grafite';

  @override
  String get appIconSage => 'Salvia';

  @override
  String get appIconNight => 'Notte';

  @override
  String get appIconMaterial => 'Material';

  @override
  String get appIconMedal => 'Medaglia';

  @override
  String get appIconGlass => 'Vetro';

  @override
  String get appIconStopwatch => 'Cronometro';

  @override
  String get appIconMarble => 'Marmo';

  @override
  String get appIconVerticons => 'Verticons';

  @override
  String get appIconMonoicons => 'Monoicons';

  @override
  String get nfcRow => 'Adesivo NFC';

  @override
  String get nfcRowHint => 'Avvicina il telefono e vedi l\'allenamento di oggi';

  @override
  String get nfcTitle => 'Adesivo NFC';

  @override
  String get nfcSubtitle => 'Un adesivo per tutta la settimana';

  @override
  String get nfcPoint1 => 'L\'allenamento di oggi, pronto';

  @override
  String get nfcPoint1Body =>
      'Avvicini il telefono e si apre la routine di oggi con i suoi esercizi. La inizi tu quando sei pronto.';

  @override
  String get nfcPoint2 => 'Nei giorni di riposo te lo dice';

  @override
  String get nfcPoint2Body => 'Se oggi è riposo lo vedrai, e puoi allenarti lo stesso se vuoi.';

  @override
  String get nfcPoint3 => 'Si scrive una volta';

  @override
  String get nfcPoint3Body =>
      'Cambia il piano quando vuoi: l\'adesivo apre sempre quello che c\'è in programma quel giorno.';

  @override
  String get nfcUse => 'Usa l\'adesivo';

  @override
  String get nfcUseHint => 'Se è spento, avvicinare l\'adesivo non fa nulla';

  @override
  String get nfcWrite => 'Scrivi un adesivo';

  @override
  String get nfcOn => 'Attivo';

  @override
  String get nfcOff => 'Spento';

  @override
  String get todayRestBody => 'Riposare fa parte del piano. I muscoli crescono mentre recuperi.';

  @override
  String get todayNotNow => 'Non ora';

  @override
  String get nfcWaitTitle => 'Avvicina l\'adesivo al telefono';

  @override
  String get nfcWaitBody => 'Appoggialo sul retro del telefono, vicino alla fotocamera, finché non vibra.';

  @override
  String get nfcTip =>
      'Va bene qualsiasi adesivo NTAG213, 215 o 216. Sono i più comuni e costano pochissimo.';

  @override
  String get nfcDoneTitle => 'Adesivo pronto';

  @override
  String get nfcDoneBody => 'Attaccalo dove lo vedrai arrivando: la borsa, la borraccia o l\'armadietto.';

  @override
  String get nfcOffTitle => 'L\'NFC è spento';

  @override
  String get nfcOffBody => 'Attiva l\'NFC nelle impostazioni del telefono per scrivere l\'adesivo.';

  @override
  String get nfcOpenSettings => 'Apri impostazioni';

  @override
  String get nfcFailTitle => 'Impossibile scriverlo';

  @override
  String get nfcErrLocked => 'Questo adesivo è bloccato e non si può scrivere.';

  @override
  String get nfcErrSmall => 'Non ci sta su questo adesivo. Usa un NTAG213 o più grande.';

  @override
  String get nfcErrLost => 'L\'adesivo si è mosso prima della fine. Tienilo fermo e riprova.';

  @override
  String get nfcErrUnsupported => 'Questo adesivo non è compatibile. Usa un NTAG213, 215 o 216.';

  @override
  String get nfcRetry => 'Riprova';

  @override
  String get raceTitle => 'Contro la tua ultima sessione';

  @override
  String raceSince(String date) {
    return 'Confronto con il $date';
  }

  @override
  String get raceAhead => 'Sei avanti';

  @override
  String get raceBehind => 'Ancora da recuperare';

  @override
  String get raceEven => 'Testa a testa';

  @override
  String get raceToday => 'Oggi';

  @override
  String get raceThen => 'Allora';

  @override
  String get raceHint =>
      'Si confrontano solo le stesse serie: se ne hai fatte 2, con le tue prime 2 di quel giorno.';

  @override
  String get placeActiveNow => 'Sei qui';

  @override
  String get placeTapToUse => 'tocca per allenarti qui';

  @override
  String get intervalDays => 'giorni';

  @override
  String goalDaysShort(int done, int target) {
    return '$done/$target giorni';
  }

  @override
  String get toolNameRpe => 'Carico da RPE';

  @override
  String get toolTitleRpe => 'Carico da RPE';

  @override
  String get toolDescRpe => 'Che peso usare per lo sforzo che vuoi';

  @override
  String get toolNameDots => 'Livello di forza';

  @override
  String get toolTitleDots => 'Livello di forza (DOTS)';

  @override
  String get toolDescDots => 'La tua forza rispetto al tuo peso';

  @override
  String rpeResultHint(int reps, String rpe) {
    return 'Per $reps ripetizioni a RPE $rpe';
  }

  @override
  String get rpeYourSet => 'Una serie appena fatta';

  @override
  String get rpeGoal => 'Cosa vuoi fare';

  @override
  String rpeOneRmLine(String value) {
    return '1RM stimato: $value';
  }

  @override
  String get rpeExplain => 'RPE 10 vuol dire che non ne facevi un’altra; 8, che te ne restavano due.';

  @override
  String get dotsBestLifts => 'I tuoi massimali';

  @override
  String get dotsSquat => 'SQUAT';

  @override
  String get dotsBench => 'PANCA PIANA';

  @override
  String get dotsDeadlift => 'STACCO';

  @override
  String dotsTotalLine(String value) {
    return 'Totale: $value';
  }

  @override
  String get dotsExplain =>
      'Confronta la tua forza con quella di chiunque, a prescindere dal peso. Usa il tuo massimale o il 1RM stimato.';

  @override
  String get dotsLevel0 => 'Principiante';

  @override
  String get dotsLevel1 => 'Intermedio';

  @override
  String get dotsLevel2 => 'Avanzato';

  @override
  String get dotsLevel3 => 'Molto avanzato';

  @override
  String get dotsLevel4 => 'Élite';

  @override
  String get toolNameWilks => 'Wilks';

  @override
  String get toolTitleWilks => 'Punteggio Wilks';

  @override
  String get toolDescWilks => 'Il punteggio classico del powerlifting';

  @override
  String get wilksExplain =>
      'La formula classica del powerlifting. DOTS l’ha sostituita nel 2020, ma molte gare e classifiche la usano ancora.';

  @override
  String get toolNameFfmi => 'FFMI';

  @override
  String get toolTitleFfmi => 'Indice di massa magra';

  @override
  String get toolDescFfmi => 'Quanto muscolo per la tua altezza';

  @override
  String get ffmiBodyFat => 'MASSA GRASSA';

  @override
  String ffmiLeanLine(String value) {
    return 'Massa magra: $value';
  }

  @override
  String get ffmiExplain =>
      'Come il BMI, ma senza il grasso: conta solo la tua massa magra. Corretto per l’altezza, così alti e bassi si confrontano in modo equo.';

  @override
  String get ffmiLevel0 => 'Sotto la media';

  @override
  String get ffmiLevel1 => 'Nella media';

  @override
  String get ffmiLevel2 => 'Sopra la media';

  @override
  String get ffmiLevel3 => 'Eccellente';

  @override
  String get ffmiLevel4 => 'Eccezionale';

  @override
  String get rpeEffortLabel => 'Sforzo (RPE)';

  @override
  String get restRowHint => 'Tra le serie, se l’esercizio non ha il suo';

  @override
  String get effortRowHint => 'Segna RPE o RIR a ogni serie';

  @override
  String get countdownHint => '3, 2, 1 prima della prima serie';

  @override
  String get keepScreenOnHint => 'Lo schermo resta acceso mentre ti alleni';

  @override
  String get demoSizeRowHint => 'Il disegno dell’esercizio durante l’allenamento';

  @override
  String get demoLoopRowHint => 'Se l’animazione si ripete o si ferma';

  @override
  String get trainReminderRowHint => 'Un promemoria nei giorni di allenamento';

  @override
  String get alarmSoundRowHint => 'Cosa suona a fine recupero';

  @override
  String get alarmStyleRowHint => 'Se suona anche in silenzioso';

  @override
  String get recommendedRowHint => 'Esercizi che ti proponiamo in Home';

  @override
  String get weightStepSetting => 'Incremento del peso';

  @override
  String get weightStepHint => 'Quanto aggiungono i pulsanti − e +';

  @override
  String get prBestWorkout => 'Miglior allenamento';

  @override
  String get mergeExercise => 'Unisci';

  @override
  String mergeExerciseInto(String name) {
    return 'Unisci $name a…';
  }

  @override
  String get mergeExerciseTitle => 'Unire gli esercizi?';

  @override
  String mergeExerciseBody(String from, String to) {
    return 'Tutto lo storico di «$from» passa a «$to». «$from» resta nella tua libreria. Non si può annullare.';
  }

  @override
  String get mergedToast => 'Storico unito';

  @override
  String get nutrition => 'Nutrizione';

  @override
  String get nutritionHomeEmpty => 'Acqua, proteine e calorie';

  @override
  String nutritionHomeDetail(String energy, int protein) {
    return '$energy · $protein g di proteine';
  }

  @override
  String get nutritionToday => 'Oggi';

  @override
  String get nutritionYesterday => 'Ieri';

  @override
  String get nutritionGoals => 'Obiettivi del giorno';

  @override
  String get kcalLabel => 'CALORIE';

  @override
  String get kcalOver => 'in più';

  @override
  String get waterLabel => 'ACQUA';

  @override
  String get waterDone => 'Obiettivo raggiunto';

  @override
  String get waterCustom => 'Altra quantità';

  @override
  String get glassSize => 'Misura del bicchiere';

  @override
  String get supplementsLabel => 'INTEGRATORI';

  @override
  String get supplementsEmpty => 'Toccane uno per aggiungerlo, o + per il tuo.';

  @override
  String get addSupplement => 'Nuovo integratore';

  @override
  String get supplementNameHint => 'Creatina, vitamina D…';

  @override
  String removeSupplementTitle(String name) {
    return 'Togliere $name?';
  }

  @override
  String get removeSupplementBody => 'Se ne vanno anche i giorni in cui l’hai segnato.';

  @override
  String get suppCreatine => 'Creatina';

  @override
  String get suppVitaminD => 'Vitamina D';

  @override
  String get suppOmega3 => 'Omega-3';

  @override
  String get suppMagnesium => 'Magnesio';

  @override
  String get suppMultivitamin => 'Multivitaminico';

  @override
  String get suppCaffeine => 'Caffeina';

  @override
  String get myFoods => 'I miei alimenti';

  @override
  String get newFood => 'Nuovo alimento';

  @override
  String get editFood => 'Modifica alimento';

  @override
  String get foodNameHint => 'Whey, fiocchi d’avena, pane…';

  @override
  String get servingLabel => 'PORZIONE';

  @override
  String get servingHint => '1 misurino · 30 g';

  @override
  String get perServing => 'PER PORZIONE';

  @override
  String get servingsLabel => 'Porzioni';

  @override
  String get foodPhotoHint => 'Su uno sfondo uniforme diventa uno sticker.';

  @override
  String get cutoutWorking => 'Ritaglio…';

  @override
  String get cutoutTry => 'Ritaglia';

  @override
  String get cutoutKeep => 'Foto intera';

  @override
  String deleteFoodTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get deleteFoodBody => 'Esce dai tuoi alimenti. Quello che hai già segnato resta.';

  @override
  String get mealBreakfast => 'Colazione';

  @override
  String get mealLunch => 'Pranzo';

  @override
  String get mealDinner => 'Cena';

  @override
  String get mealSnacks => 'Spuntini';

  @override
  String get nothingLogged => 'Ancora niente segnato.';

  @override
  String addToMeal(String meal) {
    return 'Aggiungi a $meal';
  }

  @override
  String get quickAdd => 'Aggiunta rapida';

  @override
  String get quickAddHint => 'Solo i numeri, senza salvare un alimento.';

  @override
  String get quickAddName => 'Cos’era? (facoltativo)';

  @override
  String get logFood => 'Aggiungi';

  @override
  String loggedToast(String meal) {
    return 'Aggiunto a $meal';
  }

  @override
  String get entryRemoved => 'Rimosso';

  @override
  String get goalsFromProfile => 'Calcola dal mio profilo';

  @override
  String get goalsFromProfileHint =>
      'Calorie dal tuo profilo, 1,8 g di proteine e 35 ml d’acqua per kg di peso.';

  @override
  String get kcalEaten => 'Mangiato';

  @override
  String get kcalRemaining => 'Restano';

  @override
  String waterTapHint(String amount) {
    return 'Tocca il bicchiere: + $amount';
  }

  @override
  String get shakeEmpty => 'Tocca per scegliere il tuo shake';

  @override
  String shakeTapHint(String name) {
    return 'Tocca: + $name';
  }

  @override
  String get shakePick => 'Il tuo shake';

  @override
  String get shakePickHint => 'Tocca il bicchiere e viene segnato in un colpo.';

  @override
  String get proteinLetter => 'P';

  @override
  String get carbsLetter => 'C';

  @override
  String get fatLetter => 'G';

  @override
  String get addBurnedLabel => 'Somma le calorie bruciate';

  @override
  String get addBurnedHint => 'Le calorie bruciate si stimano dalla durata degli allenamenti e dal tuo peso.';

  @override
  String get amountLabel => 'Quantità';

  @override
  String amountIn(String unit) {
    return 'Quantità ($unit)';
  }

  @override
  String get bodyweightLabel => 'Peso';

  @override
  String copiedMealToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alimenti copiati',
      one: '1 alimento copiato',
    );
    return '$_temp0';
  }

  @override
  String get deleteSavedMealBody => 'Quello che hai già segnato resta com’è.';

  @override
  String get fiberLabel => 'Fibre';

  @override
  String get sugarLabel => 'Zuccheri';

  @override
  String get sodiumLabel => 'Sodio';

  @override
  String get foodDatabase => 'Banca alimenti';

  @override
  String get kcalBurned => 'Bruciate';

  @override
  String get mealOptions => 'Opzioni del pasto';

  @override
  String get moreNutrients => 'Fibre, zuccheri e sodio';

  @override
  String ofGoal(int goal, String unit) {
    return 'su $goal $unit';
  }

  @override
  String per100(String unit) {
    return 'per 100 $unit';
  }

  @override
  String get perServingShort => 'per porzione';

  @override
  String get foodCategory => 'CATEGORIA';

  @override
  String portionUnit(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pezzi', one: '1 pezzo');
    return '$_temp0';
  }

  @override
  String portionSlice(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count fette', one: '1 fetta');
    return '$_temp0';
  }

  @override
  String portionScoop(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count misurini',
      one: '1 misurino',
    );
    return '$_temp0';
  }

  @override
  String portionTbsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cucchiai',
      one: '1 cucchiaio',
    );
    return '$_temp0';
  }

  @override
  String portionTsp(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cucchiaini',
      one: '1 cucchiaino',
    );
    return '$_temp0';
  }

  @override
  String portionCup(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count tazze', one: '1 tazza');
    return '$_temp0';
  }

  @override
  String portionGlass(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bicchieri',
      one: '1 bicchiere',
    );
    return '$_temp0';
  }

  @override
  String get recentFoods => 'Recenti';

  @override
  String recipeItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alimenti',
      one: '1 alimento',
    );
    return '$_temp0';
  }

  @override
  String get renameLabel => 'Rinomina';

  @override
  String get repeatFrom => 'Ripeti da';

  @override
  String get repeatNone => 'Ancora niente segnato per questo pasto negli altri giorni.';

  @override
  String get restDayGoals => 'Obiettivi diversi nei giorni di riposo';

  @override
  String get trainingDays => 'Giorni di allenamento';

  @override
  String get restDays => 'Giorni di riposo';

  @override
  String get trainingDay => 'Giorno di allenamento';

  @override
  String get saveAsMeal => 'Salva come pasto';

  @override
  String get savedMealNameHint => 'es. Colazione solita';

  @override
  String get savedMealToast => 'Pasto salvato';

  @override
  String get savedMeals => 'Pasti salvati';

  @override
  String get searchFoodsHint => 'Cerca alimenti';

  @override
  String get searchFoodsEmpty => 'Cerca tra oltre 500 alimenti con foto, o crea i tuoi.';

  @override
  String searchFoodsNone(String query) {
    return 'Niente per «$query». Crealo come alimento tuo.';
  }

  @override
  String get servingWeight => 'GRAMMI';

  @override
  String get weekAverage => 'Questa settimana';

  @override
  String get weekAvgEnergy => 'Media al giorno';

  @override
  String get weekAvgProtein => 'Proteine al giorno';

  @override
  String get weekEnergyOnTarget => 'Calorie in obiettivo';

  @override
  String get weekProteinOnTarget => 'Proteine in obiettivo';

  @override
  String weekProteinAvg(int grams) {
    return '$grams g di proteine al giorno';
  }

  @override
  String weekDaysOnTarget(int met, int days) {
    return '$met giorni su $days in obiettivo';
  }

  @override
  String weekLoggedDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni segnati',
      one: '1 giorno segnato',
    );
    return '$_temp0';
  }

  @override
  String get weekNoData => 'Ancora niente segnato';

  @override
  String get weekOnTargetHint =>
      'In obiettivo: calorie entro il 10 % dell’obiettivo e almeno il 90 % delle proteine.';

  @override
  String get weightGoalLabel => 'Peso obiettivo';

  @override
  String weightGoalTitle(String unit) {
    return 'Peso obiettivo ($unit)';
  }

  @override
  String weightGoalLine(String weight) {
    return 'Obiettivo $weight';
  }

  @override
  String get weightGoalNone => 'Tieni premuto per fissarlo';

  @override
  String get weightGoalReached => 'Obiettivo raggiunto';

  @override
  String weightToLose(String weight) {
    return '$weight da perdere';
  }

  @override
  String weightToGain(String weight) {
    return '$weight da prendere';
  }

  @override
  String get aminoHis => 'istidina';

  @override
  String get aminoIle => 'isoleucina';

  @override
  String get aminoLeu => 'leucina';

  @override
  String get aminoLys => 'lisina';

  @override
  String get aminoSaa => 'metionina';

  @override
  String get aminoAaa => 'fenilalanina';

  @override
  String get aminoThr => 'treonina';

  @override
  String get aminoTrp => 'triptofano';

  @override
  String get aminoVal => 'valina';

  @override
  String get animalProtein => 'Proteine animali';

  @override
  String get proteinQuality => 'Qualità delle proteine';

  @override
  String get qualityComplete => 'Completa';

  @override
  String get qualityAlmost => 'Quasi completa';

  @override
  String get qualityIncomplete => 'Incompleta';

  @override
  String get qualityNoData => 'Ancora nessun dato';

  @override
  String get qualityNoDataHint => 'Segna alimenti della banca per vedere i tuoi amminoacidi.';

  @override
  String get qualityAllCovered => 'Copri tutti e nove gli amminoacidi essenziali.';

  @override
  String qualityLimiting(String amino) {
    return 'Ti manca $amino. Abbinalo ad alimenti che ne sono ricchi.';
  }

  @override
  String qualityCoverage(int pct) {
    return 'Calcolato sul $pct % delle tue proteine: i tuoi alimenti non hanno dati sugli amminoacidi.';
  }

  @override
  String get fatTypes => 'Tipi di grassi';

  @override
  String get fatSaturated => 'Saturi';

  @override
  String get fatMono => 'Mono';

  @override
  String get fatPoly => 'Poli';

  @override
  String satLimitLine(String grams, int limit) {
    return 'Saturi $grams g su max $limit g (10 % delle calorie)';
  }

  @override
  String get sugarSodium => 'Zuccheri e sodio';

  @override
  String get shakeCard => 'Shake proteico';

  @override
  String get mealOther => 'Pasto';

  @override
  String get mealAdd => 'Aggiungi un pasto';

  @override
  String get mealAddHint => 'es. Pre-allenamento';

  @override
  String get mealsOfDay => 'Pasti della giornata';

  @override
  String get mealsHint => 'Creane quanti vuoi. Se ne togli uno, quello che c’era passa a quello sopra.';

  @override
  String get trackersTitle => 'Personalizza';

  @override
  String get trackersHint => 'Lascia solo quello che vuoi seguire.';

  @override
  String get trackersDaily => 'Riepilogo del giorno';

  @override
  String get trackersDetail => 'Nel dettaglio';

  @override
  String get trackersCards => 'Schede';

  @override
  String get prepTitle => 'Meal prep';

  @override
  String get prepNewShort => 'Nuovo lotto';

  @override
  String get prepNew => 'Nuovo lotto';

  @override
  String get prepEdit => 'Modifica lotto';

  @override
  String get prepHint => 'Segna la pentola intera una volta, poi mangiala un po’ alla volta.';

  @override
  String get prepEmpty =>
      'Hai cucinato per più giorni? Segnalo una volta e poi di’ solo quanto hai mangiato di quel che resta.';

  @override
  String get prepNameHint => 'es. Pollo e riso';

  @override
  String get prepDefaultName => 'Lotto';

  @override
  String get prepIngredients => 'Ingredienti';

  @override
  String get prepAddIngredient => 'Aggiungi ingrediente';

  @override
  String get prepCookedWeight => 'PESO COTTO';

  @override
  String prepCookedHint(String grams) {
    return 'Pesa la pentola da cotta per numeri esatti. Vuoto = peso crudo totale ($grams g).';
  }

  @override
  String get prepNeedWeight => 'Indica il peso cotto: alcuni ingredienti non hanno grammi.';

  @override
  String prepLeftOf(String left, String total) {
    return 'Restano $left di $total';
  }

  @override
  String get prepOfWhatsLeft => '% di quel che resta';

  @override
  String get prepAll => 'Tutto';

  @override
  String prepLogAmount(String grams) {
    return 'Segna $grams';
  }

  @override
  String get prepWeighLeft => 'Pesa il resto';

  @override
  String get prepFinished => 'Questo lotto è finito.';

  @override
  String get approxValues => 'Approssimativo';

  @override
  String get editValues => 'Modifica valori';

  @override
  String get editValuesHint =>
      'Cambia solo questa voce. Per correggere l’alimento la prossima volta, modificalo da I miei alimenti.';

  @override
  String get editLibraryHint => 'Si salva come alimento tuo, con la stessa foto';

  @override
  String per100Line(String energy, String unit) {
    return '$energy per 100 $unit';
  }

  @override
  String get rawLabel => 'Crudo';

  @override
  String get cookedLabel => 'Cotto';

  @override
  String get rawHint => 'Peso prima della cottura';

  @override
  String cookedHint(String factor) {
    return 'Peso da cotto (×$factor il peso crudo)';
  }

  @override
  String get servingsUnit => 'porzioni';

  @override
  String logAmount(String energy) {
    return 'Segna · $energy';
  }

  @override
  String get catFruit => 'Frutta';

  @override
  String get catVeg => 'Verdura';

  @override
  String get catMeat => 'Carne';

  @override
  String get catFish => 'Pesce';

  @override
  String get catEgg => 'Uova';

  @override
  String get catDairy => 'Latticini';

  @override
  String get catGrain => 'Cereali';

  @override
  String get catBakery => 'Pane';

  @override
  String get catLegume => 'Legumi';

  @override
  String get catNut => 'Frutta secca';

  @override
  String get catOil => 'Oli';

  @override
  String get catPantry => 'Dispensa';

  @override
  String get catDrink => 'Bevande';

  @override
  String get catSauce => 'Salse';

  @override
  String get catSpice => 'Spezie';

  @override
  String get searchFoodsPrompt => 'Cosa hai mangiato?';

  @override
  String get shelfEmpty => 'Cerca un alimento o fotografa il tuo: qui compariranno quelli che segni di più.';

  @override
  String get repeatEntry => 'Ripeti';

  @override
  String get notifSuppChannel => 'Integratori';

  @override
  String get notifSuppChannelWhy => 'Promemoria quotidiano per prendere gli integratori';

  @override
  String get energySplit => 'Da dove vengono le calorie';

  @override
  String get typicalServing => 'Porzione tipica';

  @override
  String cookedYieldLine(String factor) {
    return 'Pesa $factor× il peso da crudo';
  }

  @override
  String get readyDishes => 'Piatti';

  @override
  String weightLastLine(String weight) {
    return 'Ultima pesata $weight';
  }

  @override
  String get proteinAnimalShort => 'Animale';

  @override
  String get proteinPlantShort => 'Vegetale';

  @override
  String kcalFromMacros(String value) {
    return 'Questi macro fanno circa $value';
  }

  @override
  String get useValue => 'Usa';

  @override
  String get suppRowHint => 'Tocca per segnare · tieni premuto per i dettagli';

  @override
  String get suppPhoto => 'Foto';

  @override
  String get suppDose => 'Dose';

  @override
  String get suppDoseHint => '5 g, 2 capsule…';

  @override
  String get suppRemind => 'Ricordamelo';

  @override
  String mealPlanDefault(int n) {
    return 'Piano $n';
  }

  @override
  String get mealPlansTitle => 'Piani pasto';

  @override
  String get mealPlanNew => 'Nuovo piano';

  @override
  String fromPlan(String name) {
    return 'Da $name';
  }

  @override
  String get logPlan => 'Registra';

  @override
  String get planFromDay => 'Copia questo giorno';

  @override
  String get planNewHint =>
      'Pianifica i tuoi giorni come le tue routine, poi registra un pasto intero con un tocco.';

  @override
  String get planLogDay => 'Registra i pasti vuoti';

  @override
  String planLogged(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n alimenti registrati',
      one: '1 alimento registrato',
    );
    return '$_temp0';
  }

  @override
  String get planNoPlan => 'Nessun piano';

  @override
  String get planWeekHint => 'Tocca un giorno per assegnargli un piano.';

  @override
  String get planDuplicate => 'Duplica';

  @override
  String planDeleteTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get planDeleteBody => 'Le tue routine restano. Viene rimossa solo questa settimana salvata.';

  @override
  String get sectionBeta => 'Beta';

  @override
  String get nutritionBeta => 'Nutrizione';

  @override
  String get nutritionBetaHint => 'Pasti, acqua e integratori';

  @override
  String get foodOnlineLookupTitle => 'Ricerca online degli alimenti';

  @override
  String get foodOnlineLookupHint =>
      'Turning this on allows unknown barcodes and the app language to be sent to Open Food Facts. Camera images and scan history stay on this device; use manual entry or local history if you prefer no connection.';

  @override
  String get onboardingFoodPrivacyTitle => 'You control online access';

  @override
  String get onboardingFoodPrivacyWhy =>
      'Core food logging works offline. With online lookup enabled, an unknown barcode is sent to Open Food Facts; use manual entry or local history to stay disconnected.';

  @override
  String get foodProductImagesTitle => 'Immagini degli alimenti';

  @override
  String get foodProductImagesHint =>
      'Scarica l\'immagine dell\'alimento da Open Food Facts e conservala nella cache privata dell\'app.';

  @override
  String get foodLookupPrivacyTitle => 'Privacy nella ricerca degli alimenti';

  @override
  String get foodLookupPrivacyHint =>
      'Controlla quali dati vengono inviati durante le ricerche per codice a barre e per immagine dell\'alimento.';

  @override
  String get foodPrivacySheetTitle => 'Ricerca degli alimenti e privacy';

  @override
  String get foodPrivacySheetSubtitle =>
      'Attiva separatamente ogni funzione online. Jesselicious funziona anche offline.';

  @override
  String get foodPrivacyBarcodeTitle => 'Ricerca per codice a barre';

  @override
  String get foodPrivacyBarcodeBody =>
      'Se attiva, il codice a barre e la lingua dell\'app vengono inviati a Open Food Facts per trovare dati nutrizionali pubblici sull\'alimento. Le immagini della fotocamera, i dati sulla salute, i dettagli del profilo e il resto della cronologia non vengono inviati.';

  @override
  String get foodPrivacyBarcodeFooter =>
      'Anche senza questa impostazione puoi usare la fotocamera e l\'inserimento manuale, con la cronologia salvata sul dispositivo.';

  @override
  String get foodPrivacyImageTitle => 'Immagini degli alimenti';

  @override
  String get foodPrivacyImageBody =>
      'Se attivi questa funzione separatamente, Jesselicious segue l\'indirizzo dell\'immagine fornito da Open Food Facts e scarica una piccola immagine del fronte della confezione. Il server dell\'immagine può vedere il tuo indirizzo IP e che è stata richiesta un\'immagine dell\'alimento.';

  @override
  String get foodPrivacyImageFooter =>
      'Le immagini restano solo nella cache privata dell\'app. Non vengono aggiunte a Foto e non viene richiesta l\'autorizzazione di archiviazione.';

  @override
  String get foodPrivacyRetentionTitle => 'Conservazione ed eliminazione';

  @override
  String get foodPrivacyRetentionBody =>
      'La cronologia delle ricerche viene conservata in locale. Cancellando la cronologia delle scansioni elimini anche le immagini degli alimenti nella cache. Disattivando le immagini si bloccano i download futuri e si svuota la cache privata dell\'app.';

  @override
  String get foodPrivacyRetentionFooter =>
      'Il sistema operativo può eliminare automaticamente i file della cache privata per liberare spazio.';

  @override
  String get foodPrivacyRevenueNote =>
      'Non ci sono ricavi pubblicitari né link affiliati. Puoi tenere attiva la ricerca online e lasciare disattivate le immagini degli alimenti.';

  @override
  String get scannerLookupTitle => 'Send this barcode for online lookup?';

  @override
  String get scannerLookupBody =>
      'Allowing this lookup sends the barcode and app language outside Jesselicious to Open Food Facts. Camera images, workout data, and profile data are not included. You can cancel and enter the product manually.';

  @override
  String get scannerLookupAllow => 'Send to Open Food Facts';

  @override
  String get scannerLookupFailed => 'Impossibile trovare l\'alimento. Riprova o inseriscilo manualmente.';

  @override
  String get scannerLookupTimeout =>
      'Il servizio di ricerca ha impiegato troppo tempo a rispondere. Controlla la connessione e riprova.';

  @override
  String get scannerLookupNetwork =>
      'Nessuna connessione disponibile per cercare l\'alimento. Puoi usare un alimento salvato in locale o inserirlo manualmente.';

  @override
  String get scannerCameraPermissionTitle => 'Accesso alla fotocamera disattivato';

  @override
  String get scannerCameraPermissionBody =>
      'Consenti l\'accesso alla fotocamera nelle impostazioni dell\'app per scansionare i codici a barre. L\'inserimento manuale e la cronologia locale restano disponibili.';

  @override
  String get scannerCameraOpenSettings => 'Apri le impostazioni dell\'app';

  @override
  String get scannerCameraUnavailableTitle => 'Fotocamera non disponibile';

  @override
  String get scannerCameraUnavailable =>
      'Impossibile avviare la fotocamera. Chiudi le altre app che la stanno usando e riprova, oppure inserisci l\'alimento manualmente.';

  @override
  String get scannerHistoryTooltip => 'Cronologia delle scansioni';

  @override
  String get scannerFlashTooltip => 'Attiva o disattiva il flash';

  @override
  String get scannerAimBarcode => 'Inquadra il codice a barre nel riquadro';

  @override
  String get scannerEnterManually => 'Inserisci un alimento manualmente';

  @override
  String get scannerCameraLocal =>
      'Camera processing is local. Scanning an unknown product may open an online lookup; nothing is sent unless you allow it.';

  @override
  String get scannerEnergy => 'Energia';

  @override
  String get scannerProtein => 'Proteine';

  @override
  String get scannerCarbohydrates => 'Carboidrati';

  @override
  String get scannerFat => 'Grassi';

  @override
  String get scannerFiber => 'Fibre';

  @override
  String get scannerSugar => 'Zuccheri';

  @override
  String get scannerSodium => 'Sodio';

  @override
  String get scannerImageCached => 'Immagine dell\'alimento salvata nella cache di questo dispositivo.';

  @override
  String scannerServing(String serving) {
    return 'Porzione: $serving';
  }

  @override
  String get scannerNoValues =>
      'Non sono indicati valori nutrizionali. Puoi inserirli nell\'editor degli alimenti.';

  @override
  String get scannerSource =>
      'Fonte: Open Food Facts (ODbL). Valori per 100 g/ml; controllali sulla confezione.';

  @override
  String get scannerUseValues => 'Usa questi valori';

  @override
  String get scannerClearTitle => 'Cancellare la cronologia delle scansioni?';

  @override
  String get scannerClearBody =>
      'Rimuove da questo dispositivo gli alimenti dello scanner salvati in locale.';

  @override
  String get scannerClearConfirm => 'Cancella la cronologia';

  @override
  String get scannerHistoryTitle => 'Cronologia delle scansioni';

  @override
  String get scannerHistorySubtitle => 'Salvata in locale per riutilizzarla offline';

  @override
  String get scannerHistoryEmpty => 'Non hai ancora scansionato alimenti';

  @override
  String get scannerManualInvalid => 'Inserisci un codice a barre EAN/UPC valido e il nome dell\'alimento.';

  @override
  String get scannerManualTitle => 'Inserisci un alimento manualmente';

  @override
  String get scannerManualSubtitle => 'Non servono fotocamera né catalogo online';

  @override
  String get scannerBarcode => 'Codice a barre';

  @override
  String get scannerProductName => 'Nome dell\'alimento';

  @override
  String get scannerServingLabel => 'Porzione';

  @override
  String get scannerServingExample => 'es. 30 g o 250 ml';

  @override
  String get nutritionAboutTitle => 'Informazioni sulla nutrizione';

  @override
  String get nutritionAboutSub => 'What it does, and where its boundaries are.';

  @override
  String get nutritionAboutWhatTitle => 'Parte del tuo allenamento';

  @override
  String get nutritionAboutWhat =>
      'Un modo semplice per segnare pasti, acqua, proteine e integratori accanto ai tuoi allenamenti. Jesselicious è prima di tutto un’app da palestra: la nutrizione c’è per avere tutto in un unico posto, non per sostituire un’app di diete.';

  @override
  String get nutritionAboutScanTitle => 'La scansione è una tua scelta';

  @override
  String get nutritionAboutScan =>
      'Puoi usare la fotocamera in locale senza inviare immagini. La ricerca facoltativa per codice a barre invia a Open Food Facts solo il codice a barre e la lingua dell\'app; il download delle immagini degli alimenti richiede un consenso separato. Inserimento manuale e cronologia locale delle scansioni restano disponibili anche se entrambe le opzioni sono disattivate.';

  @override
  String get nutritionAboutLocalTitle => 'Tutto sul tuo telefono';

  @override
  String get nutritionAboutLocal =>
      'The bundled food library, your food log, edits, and photos are stored on this device. Exports, backups, optional online lookup, and connected integrations are separate choices.';

  @override
  String get nutritionAboutBetaTitle => 'Ancora in beta';

  @override
  String get nutritionAboutBeta =>
      'Missing something? Suggest it on GitHub. You can turn Nutrition off in Settings; existing local records remain unless you choose to delete them.';

  @override
  String get nutritionAboutSuggest => 'Proponi un’idea';

  @override
  String get nutritionAboutOk => 'Ho capito';

  @override
  String get planShare => 'Condividi';

  @override
  String get planImport => 'Importa un piano';

  @override
  String planImported(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n piani importati',
      one: '1 piano importato',
    );
    return '$_temp0';
  }

  @override
  String get planImportNone => 'Questo file non contiene piani pasto.';

  @override
  String get planMoveUp => 'Sposta su';

  @override
  String get planMoveDown => 'Sposta giù';

  @override
  String get cutoutEdit => 'Ritocca il ritaglio';

  @override
  String get cutoutEditHint =>
      'Trascina per cancellare o ripristinare. Tocca un\'area per toglierla o rimetterla intera. Pizzica per ingrandire.';

  @override
  String get cutoutErase => 'Cancella';

  @override
  String get cutoutRestore => 'Ripristina';

  @override
  String get cutoutReset => 'Torna all\'automatico';

  @override
  String get cutoutByHand => 'Ritaglia a mano';

  @override
  String notifSuppTitleFor(String names) {
    return 'È ora di prendere: $names';
  }

  @override
  String get notifSuppTap => 'Segnalo in Jesselicious quando l\'hai preso.';

  @override
  String get suppNoneToday => 'Niente da prendere oggi.';

  @override
  String get suppOtherDays => 'Altri giorni';

  @override
  String suppEveryN(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'Ogni $n giorni', one: 'Ogni giorno');
    return '$_temp0';
  }

  @override
  String get suppDaily => 'Ogni giorno';

  @override
  String suppFromDate(String date) {
    return 'dal $date';
  }

  @override
  String suppUntilDate(String date) {
    return 'fino al $date';
  }

  @override
  String get suppSomeDays => 'Alcuni giorni';

  @override
  String get suppEveryShort => 'Ogni X giorni';

  @override
  String get suppWhen => 'Quando';

  @override
  String get suppEveryLead => 'Ogni';

  @override
  String suppEveryTail(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'giorni', one: 'giorno');
    return '$_temp0';
  }

  @override
  String get suppStarts => 'Inizio';

  @override
  String get suppEnds => 'Fine';

  @override
  String get suppTomorrow => 'Domani';

  @override
  String get suppPickDate => 'Scegli una data';

  @override
  String get suppNever => 'Mai';

  @override
  String get suppOneWeek => 'Tra 1 settimana';

  @override
  String get suppOneMonth => 'Tra 1 mese';

  @override
  String get planPickHint => 'Scegli il piano per questo giorno o creane uno nuovo.';

  @override
  String planSetForDay(String day) {
    return 'Piano impostato per $day';
  }

  @override
  String get planSaved => 'Piano salvato';

  @override
  String get planDiscardTitle => 'Scartare le modifiche?';

  @override
  String get planDiscardBody => 'Quello che hai cambiato non verrà salvato.';

  @override
  String get planDiscard => 'Scarta';

  @override
  String get planEdit => 'Modifica piano';

  @override
  String get planNameHint => 'Estate, viaggio…';

  @override
  String get planDaysQuestion => 'Quali giorni?';

  @override
  String get planDaysHint => 'In quei giorni compare in Nutrizione, così lo registri con un tocco.';

  @override
  String get planDaysNone => 'Scegli almeno un giorno, o non comparirà da nessuna parte.';

  @override
  String get planNothingToLog => 'Quei pasti sono già registrati';

  @override
  String get planSave => 'Salva piano';

  @override
  String get planToday => 'Piano di oggi';

  @override
  String get planLogRest => 'Registra il resto';

  @override
  String get dishNew => 'Crea il mio piatto';

  @override
  String get dishNewHint => 'Scegli ingredienti e quantità, salvalo e registralo con un tocco.';

  @override
  String get dishEdit => 'Modifica piatto';

  @override
  String get dishNameHint => 'Es. Le lenticchie della mamma';

  @override
  String get dishIngredients => 'Ingredienti';

  @override
  String get dishEmptyHint => 'Aggiungi cosa contiene con la quantità che mangi di solito.';

  @override
  String get dishSave => 'Salva piatto';

  @override
  String get dishNeedsName => 'Dagli un nome';

  @override
  String get dishNeedsItems => 'Aggiungi almeno un ingrediente';

  @override
  String get suppHistory => 'Ultimi 14 giorni';

  @override
  String suppTakenOf(int n, int total) {
    return '$n di $total presi';
  }

  @override
  String get suppNoReminder => 'Nessun promemoria';

  @override
  String get suppMarkTaken => 'Segna come preso';

  @override
  String get suppUnmark => 'Togli il segno';

  @override
  String get suppEdit => 'Modifica';

  @override
  String get mealMoveTo => 'Sposta in';

  @override
  String get mealClear => 'Svuota pasto';

  @override
  String get mealCleared => 'Pasto svuotato';

  @override
  String movedMealToast(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count alimenti spostati',
      one: '1 alimento spostato',
    );
    return '$_temp0';
  }

  @override
  String get repeatWholeDay => 'Ripeti tutto il giorno';

  @override
  String createFoodNamed(String name) {
    return 'Crea “$name”';
  }

  @override
  String get entryDay => 'Giorno';

  @override
  String get movedToDay => 'Spostato';

  @override
  String get favFoodsHint => 'Tocca ☆ su un alimento';

  @override
  String get favFoodsEmpty => 'Tocca la stella su un alimento per tenerlo qui, a portata di tocco.';

  @override
  String savedMealsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count pasti', one: '1 pasto');
    return '$_temp0';
  }

  @override
  String get savedMealsEmpty => 'Salva un pasto dal suo menu ••• o crea il tuo piatto.';

  @override
  String get sugarLimitLabel => 'Limite di zucchero';

  @override
  String get sodiumLimitLabel => 'Limite di sodio';

  @override
  String get waterOptions => 'Opzioni acqua';

  @override
  String get waterNone => 'Ancora nessuna acqua registrata.';

  @override
  String get waterDailyGoal => 'Acqua al giorno';

  @override
  String get trackersScreen => 'Schermo';

  @override
  String get vesselMotion => 'Acqua in movimento e shaker';

  @override
  String get vesselMotionHint =>
      'Disattivalo se lo schermo sembra lento: i bicchieri si riempiono comunque, smettono solo di muoversi.';

  @override
  String get planFixedWeek => 'Settimana fissa';

  @override
  String get planRotation => 'Rotazione';

  @override
  String get rotationTitle => 'ROTAZIONE';

  @override
  String get rotationHint => 'Tocca alla successiva dopo l’ultimo allenamento, qualunque sia il giorno.';

  @override
  String get rotationEmpty => 'Aggiungi le routine nell’ordine in cui le farai: A, B, C…';

  @override
  String rotationProgress(int done, int total) {
    return '$done di $total fatte in questo giro';
  }

  @override
  String get rotationNext => 'Prossima';

  @override
  String get rotationAdd => 'Aggiungi routine';

  @override
  String get rotationPickHint => 'Vanno nell’ordine in cui le tocchi.';

  @override
  String get rotationSkip => 'Passa alla successiva';

  @override
  String get rotationRestart => 'Nuovo giro';

  @override
  String get rotationMakeNext => 'Rendila la prossima';

  @override
  String get rotationRemove => 'Togli dalla rotazione';

  @override
  String rotationPlace(int n, int total) {
    return '$n di $total della rotazione';
  }

  @override
  String get moveToDay => 'Sposta a un altro giorno';

  @override
  String get moveToDayHint => 'Solo questa volta; il piano settimanale resta uguale.';

  @override
  String get movedToast => 'Allenamento spostato';

  @override
  String get backToPlan => 'Torna al piano settimanale';

  @override
  String get tomorrow => 'Domani';

  @override
  String get untrainedTab => 'Trascurati';

  @override
  String get untrainedRecent => 'Recente';

  @override
  String get untrainedLong => 'Tempo fa';

  @override
  String untrainedWaiting(String list) {
    return 'Fermi da più tempo: $list';
  }

  @override
  String get untrainedAllRecent => 'Tutti i muscoli hanno lavorato questa settimana. Ottimo.';

  @override
  String trainedAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n giorni fa',
      one: 'Allenato ieri',
      zero: 'Allenato oggi',
    );
    return '$_temp0';
  }

  @override
  String get neverTrained => 'Non ancora allenato';

  @override
  String get layoutSetting => 'Vista allenamento';

  @override
  String get layoutCards => 'Schede';

  @override
  String get layoutList => 'Lista';

  @override
  String get layoutHint =>
      'Le schede mostrano un esercizio alla volta. La lista mostra tutto l’allenamento in una schermata, serie per serie.';

  @override
  String get layoutRowHint => 'Un esercizio alla volta o tutto in lista';

  @override
  String get previousCol => 'PRECEDENTE';

  @override
  String get usePrevious => 'Usa i valori dell’ultima volta';

  @override
  String get skipShort => 'Salta';

  @override
  String get moveUp => 'Sposta su';

  @override
  String get moveDown => 'Sposta giù';

  @override
  String get widgetNutritionOff => 'Attiva Nutrizione in Impostazioni › Beta per usare questo widget.';

  @override
  String get widgetPickShake => 'Scegli il tuo shake';

  @override
  String get heatRangeSetting => 'Calendario attività';

  @override
  String get heatRangeWeeks => '12 settimane';

  @override
  String get heatRangeYear => '12 mesi';

  @override
  String get heatRangeHint =>
      '12 mesi mostra tutto l’anno. Scorri di lato per tornare indietro, fino al tuo primo allenamento.';

  @override
  String get pdfPlan => 'Piano in PDF';

  @override
  String get pdfPlanHint =>
      'Un foglio pulito con la tua settimana e ogni routine, pronto da stampare o inviare.';

  @override
  String get pdfExport => 'Esporta in PDF';

  @override
  String get pdfFooter => 'Free and open source - core features work offline';

  @override
  String get shakeTag => 'È uno shake';

  @override
  String get shakeTagHint => 'Compare in Il tuo shake';

  @override
  String get shakeNone => 'Segna i tuoi shake e qui compariranno solo quelli.';

  @override
  String get shakeMarkLabel => 'SEGNA COME SHAKE';

  @override
  String get shakeNew => 'Nuovo shake';

  @override
  String get shakeUntag => 'Non è uno shake';

  @override
  String get pdfKicker => 'PIANO DI ALLENAMENTO';

  @override
  String get pdfStatDays => 'GIORNI / SETT.';

  @override
  String get pdfStatMinutes => 'MIN / ALLENAMENTO';

  @override
  String pdfMinutes(int n) {
    return '≈ $n min';
  }

  @override
  String get workoutNotesTitle => 'Note dell’esercizio';

  @override
  String get workoutNoteEvery => 'Ogni volta';

  @override
  String get workoutNoteNext => 'La prossima volta';

  @override
  String get workoutNoteEveryHint => 'Compare ogni volta che fai l’esercizio. Ideale per sedile o cavo.';

  @override
  String get workoutNoteNextHint => 'Compare solo la prossima volta, poi sparisce.';

  @override
  String workoutNoteFromLast(String date) {
    return 'Dall’ultima volta · $date';
  }

  @override
  String get workoutNoteHint => 'Sedile al foro 2, cavo a 19…';

  @override
  String get notePinWorkout => 'Mostra durante l’allenamento';

  @override
  String get assistedSetting => 'Macchina assistita';

  @override
  String get assistedSettingHint => 'Il peso ti aiuta, quindi meno è meglio: record e suggerimenti scendono.';

  @override
  String get assistedRecordHint => 'Meno assistenza';

  @override
  String get trainAgainLabel => 'Non ti sei ancora allenato? Ricordamelo';

  @override
  String get trainAgainOff => 'No';

  @override
  String trainAgainAfter(int n) {
    return '+$n h';
  }

  @override
  String get trainAgainHint => 'Una sola volta, e solo se quel giorno non hai registrato allenamenti.';

  @override
  String get notifTrainAgainBody => 'Sei ancora in tempo per allenarti oggi.';

  @override
  String nextDeload(int n) {
    return 'più leggero: $n allenamenti di fila senza tutte le ripetizioni';
  }

  @override
  String get historyTitle => 'Cronologia';

  @override
  String historyWorkouts(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n ALLENAMENTI',
      one: '1 ALLENAMENTO',
    );
    return '$_temp0';
  }

  @override
  String get historyEmpty => 'Nessun allenamento questo mese';

  @override
  String get historyEmptyHint => 'Scorri di lato o usa le frecce per vedere altri mesi.';

  @override
  String historyMore(int n) {
    return '+$n altri';
  }

  @override
  String get stopwatch => 'Cronometro';

  @override
  String get proteinSource => 'Fonte di proteine';

  @override
  String get proteinMixedShort => 'Mista';

  @override
  String get kcalActive => 'attive';

  @override
  String get kcalEstimated => 'stimate';

  @override
  String get kcalYours => 'il tuo valore';

  @override
  String kcalTotalRest(String value) {
    return '$value in totale, contando ciò che bruci a riposo';
  }

  @override
  String get inclineLabel => 'Inclinazione';

  @override
  String get kcalUseOwn => 'Usa il mio valore';

  @override
  String get kcalBackToEstimate => 'Torna alla stima';

  @override
  String get kcalNeedsData => 'Aggiungi distanza e tempo per stimare le calorie';

  @override
  String get kcalHowEstimated => 'Stimate da distanza, tempo, inclinazione e il tuo peso (formula ACSM).';

  @override
  String get kcalOwnTitle => 'Calorie attive';

  @override
  String get planMine => 'Il mio piano';

  @override
  String get planNew => 'Nuovo piano';

  @override
  String get planSaveWeek => 'Salva questa settimana';

  @override
  String get planSaveWeekHint => 'Tieni la settimana attuale come piano a cui tornare';

  @override
  String get planEmptyWeek => 'Inizia una settimana vuota';

  @override
  String get planEmptyWeekHint => 'La settimana attuale resta salvata come piano';

  @override
  String get planName => 'Nome del piano';

  @override
  String get planRename => 'Rinomina';

  @override
  String get planDelete => 'Elimina piano';

  @override
  String get plansHint => 'Le modifiche alla settimana si salvano nel piano scelto';

  @override
  String get progression => 'Progressione';

  @override
  String get progManual => 'Manuale';

  @override
  String get progManualHint => 'Nessun suggerimento: scegli tu ogni peso.';

  @override
  String get progLinear => 'Lineare';

  @override
  String get progLinearHint => 'Completa tutte le ripetizioni e il peso sale.';

  @override
  String get progDouble => 'Doppia progressione';

  @override
  String get progDoubleHint => 'Più ripetizioni fino al massimo del range, poi più peso.';

  @override
  String get progVolume => 'Ripetizioni, serie e peso';

  @override
  String get progVolumeHint => 'Ripetizioni fino al massimo, poi una serie in più, poi più peso.';

  @override
  String get progAmrap => 'Ultima serie a cedimento';

  @override
  String get progAmrapHint =>
      'Ultima serie: tutte le ripetizioni che puoi. Se raddoppi l\'obiettivo, sale il doppio.';

  @override
  String get progStep => 'Aumento di peso';

  @override
  String get progRange => 'Range di ripetizioni';

  @override
  String get progSets => 'Serie';

  @override
  String get progDeload => 'Più leggero dopo';

  @override
  String progFails(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n mancate', one: '1 mancata');
    return '$_temp0';
  }

  @override
  String get progDeloadPct => 'Riduci del';

  @override
  String get progApply => 'Compila il prossimo allenamento';

  @override
  String get progApplyHint => 'Spento, appare solo come suggerimento.';

  @override
  String get nextMoreReps => 'stesso peso, una ripetizione in più';

  @override
  String get nextAddSet => 'una serie in più';

  @override
  String get nextAmrap => 'ultima serie: tutte quelle che puoi';

  @override
  String fillDay(String amount) {
    return 'Completa la giornata · $amount';
  }

  @override
  String leftAfterKcal(String kcal) {
    return 'Ti resteranno $kcal';
  }

  @override
  String leftAfterBoth(String kcal, String grams) {
    return 'Ti resteranno $kcal e $grams g di proteine';
  }

  @override
  String leftAfterOver(String kcal) {
    return '$kcal oltre il tuo obiettivo';
  }

  @override
  String perDayUnit(String unit) {
    return '$unit al giorno';
  }

  @override
  String get byZone => 'Per zona';

  @override
  String get importAlreadyHave => 'Hai già queste routine. Puoi aggiungerle di nuovo come copia.';

  @override
  String get importAsCopy => 'Aggiungi come copia';

  @override
  String get routineExerciseNote => 'Nota della routine';

  @override
  String get importRoutineNotes => 'Aggiungi le note della routine mancanti';

  @override
  String get routineNotesAdded => 'Note della routine aggiunte';

  @override
  String get importOwned => 'Già tua';

  @override
  String get setDuplicated => 'Serie duplicata';

  @override
  String get setTypeCluster => 'Cluster';

  @override
  String get setTypeClusterInfo =>
      'Una serie divisa in piccoli blocchi con 15–30 secondi tra l’uno e l’altro. Segna le ripetizioni totali.';

  @override
  String timesBodyweight(String value) {
    return '$value× il tuo peso corporeo';
  }

  @override
  String get archiveRoutine => 'Archivia routine';

  @override
  String get routineArchived => 'Routine archiviata';

  @override
  String get archivedRoutines => 'Archiviate';

  @override
  String get autoBackup => 'Backup automatico';

  @override
  String get autoBackupHint =>
      'Salva uno ZIP con tutti i tuoi dati nella cartella che scegli. Sincronizza quella cartella con Nextcloud, Syncthing o un\'altra app per avere una copia fuori dal telefono.';

  @override
  String get autoBackupFolder => 'Scegli cartella';

  @override
  String get autoBackupNoFolder => 'Nessuna cartella';

  @override
  String get autoBackupOff => 'Disattivato';

  @override
  String get autoBackupWorkout => 'Dopo ogni allenamento';

  @override
  String get autoBackupDaily => 'Una volta al giorno';

  @override
  String get autoBackupWeekly => 'Una volta a settimana';

  @override
  String get autoBackupOnLeave => 'Quando esci dall\'app';

  @override
  String get autoBackupKeep => 'Copie da tenere';

  @override
  String get autoBackupNow => 'Fai backup ora';

  @override
  String autoBackupLast(String when) {
    return 'Ultimo backup $when';
  }

  @override
  String get autoBackupNever => 'Ancora nessun backup';

  @override
  String get autoBackupLost => 'Non è stato possibile salvare l\'ultimo backup. Scegli di nuovo la cartella.';

  @override
  String get autoBackupSaved => 'Backup salvato';

  @override
  String get prepPortions => 'Porzioni';

  @override
  String get rotationAddRest => 'Aggiungi un giorno di riposo';

  @override
  String get rotationRestHint => 'Passa da sola il giorno dopo';

  @override
  String get rotationRestToday => 'Oggi';

  @override
  String get rotationSkipRest => 'Salta questo riposo';

  @override
  String rotationRestUpNext(String name) {
    return 'Poi: $name';
  }

  @override
  String get trainAnyway => 'Allenati lo stesso';

  @override
  String get healthTitle => 'Salute';

  @override
  String get healthDashboard => 'Cronologia della salute';

  @override
  String get healthDashboardHint => 'La tua salute a colpo d\'occhio';

  @override
  String get healthWeightSource =>
      'Cronologia Jesselicious · misurazioni manuali, dati delle bilance e dati importati';

  @override
  String get healthStress => 'Stress';

  @override
  String get healthStressSource => 'Le tue registrazioni dell\'umore · autovalutazione da 1 a 5';

  @override
  String get healthWorkoutHeart => 'Frequenza cardiaca media dell\'intero allenamento';

  @override
  String get healthSetting => 'Dati sulla salute';

  @override
  String get healthSettingHint => 'Dati di Health Connect in Progressi';

  @override
  String get healthPickTitle => 'Dati sulla salute';

  @override
  String get healthPickHint =>
      'Scegli cosa prendere da Health Connect. Android chiede una volta per ciascuno. Viene solo letto e non lascia mai il telefono.';

  @override
  String get healthGroupHeart => 'Cuore';

  @override
  String get healthGroupVitals => 'Parametri vitali';

  @override
  String get healthGroupActivity => 'Attività';

  @override
  String get healthRestingHr => 'Frequenza cardiaca a riposo';

  @override
  String get healthHeartRate => 'Frequenza cardiaca media';

  @override
  String get healthHrv => 'Variabilità cardiaca';

  @override
  String get healthVo2Max => 'VO₂ max';

  @override
  String get healthSpo2 => 'Ossigeno nel sangue';

  @override
  String get healthRespiration => 'Frequenza respiratoria';

  @override
  String get healthBloodPressure => 'Pressione sanguigna';

  @override
  String get healthTemperature => 'Temperatura corporea';

  @override
  String get healthSkinTemperatureDelta => 'Variazione della temperatura cutanea';

  @override
  String get healthSleep => 'Sonno';

  @override
  String get healthDeepSleep => 'Sonno profondo';

  @override
  String get healthRemSleep => 'Sonno REM';

  @override
  String get healthDistance => 'Distanza';

  @override
  String get healthFloors => 'Piani saliti';

  @override
  String get healthElevation => 'Dislivello positivo';

  @override
  String get healthActiveKcal => 'Calorie attive';

  @override
  String get healthTotalKcal => 'Calorie totali';

  @override
  String get heartRateWatchTitle => 'Frequenza cardiaca dall\'orologio';

  @override
  String get heartRateWatchWaiting => 'In attesa di una lettura recente dall\'orologio';

  @override
  String get heartRateBelowZone => 'Sotto le zone di allenamento stimate';

  @override
  String get heartRateZoneRecovery => 'Recupero';

  @override
  String get heartRateZoneEasy => 'Leggera';

  @override
  String get heartRateZoneAerobic => 'Aerobica';

  @override
  String get heartRateZoneThreshold => 'Soglia';

  @override
  String get heartRateZoneMaximum => 'Massima';

  @override
  String heartRateZoneRange(int zone, String name, int low, int high) {
    return 'Zona $zone · $name · $low–$high bpm';
  }

  @override
  String heartRateAgeEstimate(int age, int max) {
    return 'Età $age: frequenza massima stimata $max bpm. Queste zone sono solo indicative.';
  }

  @override
  String get heartRateZoneDisclaimer =>
      'Non è un obiettivo personalizzato né un consiglio medico. Se non ti senti bene, fermati, riposa e chiedi assistenza sanitaria.';

  @override
  String heartRateWorkoutSummary(int avg, int max) {
    return 'Media $avg bpm · massimo $max bpm';
  }

  @override
  String get healthNoData => 'Ancora nessun dato';

  @override
  String get healthReadFailed => 'Impossibile leggere';

  @override
  String get healthAllow => 'Tocca per consentire';

  @override
  String get healthHeartPermission => 'Consenti l\'accesso ai dati sulla frequenza cardiaca';

  @override
  String get healthLast7 => 'Ultimi 7 giorni';

  @override
  String get healthAvg30 => 'Media 30 giorni';

  @override
  String get healthLow => 'Minimo';

  @override
  String get healthHigh => 'Massimo';

  @override
  String get healthFrom => 'Da Health Connect · ultimi 30 giorni';

  @override
  String get healthBpm => 'bpm';

  @override
  String get healthBreaths => 'resp/min';

  @override
  String get weekTab => 'Settimana';

  @override
  String get muscleSetsList => 'Serie per muscolo';

  @override
  String get fatTrans => 'Trans';

  @override
  String get fatTypesHint => 'Facoltativo. Lascia vuoto ciò che l\'etichetta non indica.';

  @override
  String get sessionPhotos => 'Foto dell\'allenamento';

  @override
  String get sessionPhotosAdd => 'Aggiungi foto';

  @override
  String get sessionPhotosHint => 'Restano anche in Le tue foto.';

  @override
  String get ladderTitle => 'Progressione';

  @override
  String get ladderHint =>
      'Ordina i passi dal più facile al più difficile. Quando fai 3 serie da 8 per due sessioni di fila (5 nei lenti), Jesselicious ti propone il successivo.';

  @override
  String get ladderBuiltIn =>
      'Parte dalla progressione dell\'app. Aggiungi, togli o riordina i passi e diventa quella di questa routine.';

  @override
  String get ladderNone => 'Ancora nessuna. Tocca per crearne una.';

  @override
  String ladderStep(int n, int total) {
    return 'Passo $n di $total';
  }

  @override
  String get ladderAdd => 'Aggiungi passo';

  @override
  String get ladderInRoutine => 'Nella routine';

  @override
  String get ladderClear => 'Usa quella dell\'app';

  @override
  String get ladderPick => 'Scegli un passo';

  @override
  String get periodWeek => 'questa settimana';

  @override
  String get periodMonth => 'questo mese';

  @override
  String get periodYear => 'quest\'anno';

  @override
  String get periodAll => 'da sempre';

  @override
  String get settingsSearch => 'Cerca nelle impostazioni';

  @override
  String get settingsNoResults => 'Nessuna impostazione con quel nome';

  @override
  String get settingsGroupApp => 'La tua app';

  @override
  String get settingsGroupHome => 'Home ed extra';

  @override
  String get settingsGroupData => 'Dati e aiuto';

  @override
  String get healthAllowAll => 'Attiva tutto';

  @override
  String get healthSeeAll => 'Vedi tutto';

  @override
  String get healthPinTitle => 'Sulla scheda';

  @override
  String get healthPinHint => 'Scegline fino a 3 per la scheda Progressi.';

  @override
  String get blurSetting => 'Effetti sfocatura';

  @override
  String get blurSettingHint => 'Spegnilo se il telefono è lento';

  @override
  String get lowEndTitle => 'Il tuo telefono ha poca memoria';

  @override
  String get lowEndBody =>
      'Senza sfocatura tutto scorre meglio. Puoi riattivarla in Impostazioni → Generali.';

  @override
  String get lowEndOff => 'Disattiva sfocatura';

  @override
  String get lowEndKeep => 'Tienila';

  @override
  String get momentsThisMonth => 'Questo mese';

  @override
  String get momentsDays => 'Giorni con foto';

  @override
  String get awardsPick => 'Scegli per il profilo';

  @override
  String get awardsPickHint => 'Tocca quelle che vuoi nel profilo';

  @override
  String get gymPassPicture => 'Salva una foto del codice';

  @override
  String get gymPassPictureHint =>
      'Per i codici che l\'app non legge: mostra la tua foto alla massima luminosità';

  @override
  String get gymPassPictureFormat => 'Foto';

  @override
  String get gymPassUsePicture => 'Salva la foto';

  @override
  String get gymPassChangePicture => 'Cambia foto';

  @override
  String get cropTitle => 'Ritaglia il codice';

  @override
  String get cropHint => 'Sposta gli angoli finché resta solo il codice';

  @override
  String get rotatePhoto => 'Ruota';

  @override
  String get cardioNoSets => 'Il cardio non conta nelle serie settimanali per muscolo';

  @override
  String get countsAsWater => 'Conta come acqua';

  @override
  String get countsAsWaterHint => 'Per gli shake fatti con acqua: registrarlo aggiunge anche alla tua acqua';

  @override
  String get waterPerServing => 'Acqua per porzione';

  @override
  String get estOneRm => '1RM stimato';

  @override
  String get newInWorkout => 'Nuovo in questo allenamento';

  @override
  String newInWorkoutHint(String routine) {
    return 'Aggiungilo a $routine con le serie appena fatte. Il resto della scheda non cambia.';
  }

  @override
  String get addedToRoutine => 'Aggiunto';

  @override
  String get addShort => 'Aggiungi';

  @override
  String get allTimeLifted => 'SOLLEVATO';

  @override
  String get pctBodyweight => '% del peso';

  @override
  String get ofBodyweight => 'del tuo peso';

  @override
  String get recoveryStateMid => 'In recupero';

  @override
  String get recoveryStateReady => 'Pronto';

  @override
  String recoveringIn(String time) {
    return 'In recupero tra $time';
  }

  @override
  String readyIn(String time) {
    return 'Pronto tra $time';
  }

  @override
  String get recoveryReadyNow => 'Pronto per allenarlo di nuovo';

  @override
  String get restAfterThisSet => 'Recupero dopo questa serie';

  @override
  String restUsual(String time) {
    return 'Solito: $time';
  }

  @override
  String get restJustToday => 'Solo per questa serie, oggi';

  @override
  String get restUseUsual => 'Torna al recupero solito';

  @override
  String get restChange => 'Cambia';

  @override
  String get noRestTimer => 'Senza timer';

  @override
  String get sessionMuscles => 'Muscoli di questo allenamento';

  @override
  String get sessionMusclesHint =>
      'Tenue è ancora da fare, acceso è fatto. Serie per muscolo, i secondari contano metà.';

  @override
  String get miniBodySetting => 'Piccola mappa muscolare sulle schede';

  @override
  String get miniBodySettingHint => 'Muscoli di ogni routine';

  @override
  String get balanceTitle => 'Equilibrio di forza';

  @override
  String get balanceWhy => 'Come funziona';

  @override
  String get balanceGood => 'I tuoi esercizi base sono in equilibrio';

  @override
  String balanceBehind(String lift, String gap) {
    return '$lift è indietro: mancano circa $gap';
  }

  @override
  String get balanceHint =>
      'Confronta i tuoi 1RM stimati degli ultimi 4 mesi con proporzioni classiche: squat 100%, stacco 120%, panca 75%, rematore 52%, lento avanti 45%. Un esercizio molto sotto gli altri di solito è un punto debole.';

  @override
  String get balanceEven => 'In equilibrio';

  @override
  String get balanceBehindShort => 'Indietro';

  @override
  String get balanceAheadShort => 'Avanti';

  @override
  String get holdProgress => 'Progressione a tempo';

  @override
  String get holdProgressHint => 'Aggiunge secondi quando tieni tutte le serie';

  @override
  String holdProgressOn(int s) {
    return '+$s s ogni volta che tieni tutte le serie';
  }

  @override
  String get paceTitle => 'Ritmo settimanale';

  @override
  String get paceOn => 'Ritmo giusto';

  @override
  String get paceTooFast => 'Più veloce del tuo intervallo';

  @override
  String get paceTooSlow => 'Più lento del tuo intervallo';

  @override
  String get paceWrongWay => 'Nella direzione opposta';

  @override
  String get paceDrifting => 'Ti muovi più di quanto consenta mantenere';

  @override
  String get paceSetAim => 'Tocca per scegliere l’obiettivo';

  @override
  String get paceBasis =>
      'Tendenza delle tue pesate delle ultime 3 settimane, così una cena salata non ti inganna.';

  @override
  String get paceAimTitle => 'Qual è il tuo obiettivo?';

  @override
  String get paceAimHint => 'La scheda ti dice se il ritmo va bene';

  @override
  String get paceLose => 'Perdere';

  @override
  String get paceHold => 'Mantenere';

  @override
  String get paceGain => 'Aumentare';

  @override
  String get paceAuto => 'Automatico';

  @override
  String get paceLoseRange => 'Dallo 0,5 all’1% del peso a settimana';

  @override
  String get paceHoldRange => 'Entro lo 0,25% a settimana';

  @override
  String get paceGainRange => 'Dallo 0,25 allo 0,5% del peso a settimana';

  @override
  String get paceAutoHint => 'Dal tuo peso obiettivo';

  @override
  String get weekShort => 'sett.';

  @override
  String get weightStack => 'Pacco pesi';

  @override
  String get weightStackHint =>
      'I pesi reali di questa macchina. + e −, progressione e scarichi cadono solo su questi.';

  @override
  String get weightStackOff => 'Spento: passi di peso normali';

  @override
  String get stackFrom => 'Da';

  @override
  String get stackTo => 'A';

  @override
  String get stackEvery => 'Ogni';

  @override
  String get stackFill => 'Riempi il pacco';

  @override
  String get stackTapToFix => 'Tocca un peso per correggerne uno strano o toglierlo.';

  @override
  String get stackAddWeight => 'Aggiungi un peso';

  @override
  String get stackEditWeight => 'Peso al perno';

  @override
  String get stackClear => 'Togli il pacco';

  @override
  String stackCount(int n) {
    return '$n pesi';
  }

  @override
  String get healthLinksTitle => 'Con i tuoi allenamenti';

  @override
  String get healthLinkHeart => 'Battito dal tuo orologio';

  @override
  String get healthLinkHeartHint => 'Battito medio e massimo di ogni allenamento, da qualsiasi orologio';

  @override
  String get healthLinkWeight => 'Pesate da altre app';

  @override
  String get healthLinkWeightHint =>
      'Le pesate della bilancia degli ultimi 30 giorni. Non sovrascrive mai una che hai scritto tu.';

  @override
  String get healthLinkDenied => 'Health Connect non ha dato il permesso';

  @override
  String get healthOpenSettings => 'Apri';

  @override
  String hrMaxShort(int bpm) {
    return 'max $bpm';
  }

  @override
  String get setNote => 'Nota per questa serie';

  @override
  String get setNoteHint => 'Presa, un fastidio, un consiglio che ha funzionato…';

  @override
  String setNoteLast(String note) {
    return 'L’ultima volta: $note';
  }

  @override
  String get lastTimeNotes => 'L’ultima volta';

  @override
  String setNoteLine(int n, String note) {
    return 'Serie $n · $note';
  }

  @override
  String get newMeasure => 'Nuova misura';

  @override
  String get newMeasureHint => 'Quello che vuoi seguire: polso, battito a riposo, acqua corporea…';

  @override
  String get measureKindLength => 'Lunghezza';

  @override
  String get measureKindLengthHint => 'In cm o pollici, come le altre';

  @override
  String get measureKindOther => 'Altro';

  @override
  String get measureKindOtherHint => 'Con la tua unità';

  @override
  String get measureUnit => 'Unità';

  @override
  String get measureUnitHint => 'mm, bpm, kg…';

  @override
  String get measureNameHint => 'Polso, battito a riposo…';

  @override
  String get measureRename => 'Rinomina';

  @override
  String measureDeleteTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get measureDeleteBody => 'Se ne vanno anche tutti i valori che hai segnato.';

  @override
  String get measureDelete => 'Elimina questa misura';

  @override
  String get measureEvery => 'Ricordami di misurare';

  @override
  String measureNextIn(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Tra $n giorni',
      one: 'Domani',
      zero: 'Oggi',
    );
    return '$_temp0';
  }

  @override
  String get measureDueNow => 'È ora di misurare';

  @override
  String get notifMeasureChannel => 'Misure corporee';

  @override
  String get notifMeasureChannelWhy => 'Un avviso quando è ora di rimisurarti.';

  @override
  String get notifMeasureTitle => 'È ora di misurarti';

  @override
  String notifMeasureBody(int n) {
    return '$n giorni dall’ultima volta. Stesso punto, stessa ora del giorno.';
  }

  @override
  String get healthLinkWrite => 'Salva i tuoi allenamenti';

  @override
  String get healthLinkWriteHint =>
      'Ogni allenamento finito va a Health Connect con orario e tipo, così lo contano anche le altre app. Invia anche gli ultimi 30 giorni.';

  @override
  String get healthWorkoutTitle => 'Allenamento';

  @override
  String get circuits => 'Circuiti a tempo';

  @override
  String get circuitsHint => 'Lavoro e pausa a cronometro, giro dopo giro';

  @override
  String get newCircuit => 'Nuovo circuito';

  @override
  String get editCircuit => 'Modifica circuito';

  @override
  String get circuitDefaultName => 'Circuito';

  @override
  String get circuitNameHint => 'Nome, tipo Finale core';

  @override
  String get circuitRounds => 'Giri';

  @override
  String get circuitRoundRest => 'Pausa tra i giri';

  @override
  String get circuitWork => 'Lavoro';

  @override
  String get circuitRest => 'Pausa';

  @override
  String get circuitAdd => 'Aggiungi esercizio';

  @override
  String get circuitEmpty =>
      'Aggiungi gli esercizi nell’ordine in cui li farai. Uno può esserci due volte, come il plank laterale per lato.';

  @override
  String circuitSummary(int steps, int rounds, String time) {
    String _temp0 = intl.Intl.pluralLogic(
      steps,
      locale: localeName,
      other: '$steps esercizi',
      one: '1 esercizio',
    );
    String _temp1 = intl.Intl.pluralLogic(rounds, locale: localeName, other: '$rounds giri', one: '1 giro');
    return '$_temp0 · $_temp1 · $time';
  }

  @override
  String get circuitStart => 'Inizia';

  @override
  String get circuitGetReady => 'Preparati';

  @override
  String circuitRoundOf(int n, int total) {
    return 'Giro $n di $total';
  }

  @override
  String circuitNext(String name) {
    return 'Poi: $name';
  }

  @override
  String get circuitFinishLine => 'L’ultimo e hai finito';

  @override
  String get circuitDone => 'Circuito fatto';

  @override
  String circuitDoneBody(String time) {
    return '$time · salvato nella tua cronologia';
  }

  @override
  String get circuitStopTitle => 'Fermare il circuito?';

  @override
  String get circuitStopBody => 'Quello che hai fatto finora viene salvato nella cronologia.';

  @override
  String get circuitStop => 'Ferma';

  @override
  String get circuitKeepGoing => 'Continua';

  @override
  String circuitDeleteTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get circuitDeleteBody => 'Gli allenamenti già fatti con questo restano nella cronologia.';

  @override
  String get circuitPickExercise => 'Scegli un esercizio';

  @override
  String get circuitNoSteps => 'Aggiungi almeno un esercizio';

  @override
  String get circuitPrevious => 'Precedente';

  @override
  String get circuitUpNext => 'Ora tocca a';

  @override
  String get foodGroupNew => 'Nuova categoria';

  @override
  String get foodGroupHint => 'Piatti pronti, surgelati…';

  @override
  String foodGroupCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n alimenti',
      one: '1 alimento',
      zero: 'Ancora nessun alimento',
    );
    return '$_temp0';
  }

  @override
  String foodGroupDeleteTitle(String name) {
    return 'Eliminare $name?';
  }

  @override
  String get foodGroupDeleteBody => 'I tuoi alimenti restano, solo senza questa categoria.';

  @override
  String onbHello(String name) {
    return 'Ciao, $name';
  }

  @override
  String get onbPlaceHero => 'esercizi che puoi fare';

  @override
  String get settingsRests => 'Recuperi';

  @override
  String get settingsDuring => 'Durante l’allenamento';

  @override
  String get settingsLook => 'Aspetto';

  @override
  String get importCardTitle => 'Porta qui i tuoi allenamenti';

  @override
  String get importCardBody => 'Da Hevy, Strong, FitNotes e altre';

  @override
  String get checkInTitle => 'Come stavi?';

  @override
  String get checkInSleep => 'Sonno';

  @override
  String get checkInEnergy => 'Energia';

  @override
  String get checkInSkip => 'Facoltativo';

  @override
  String get checkInLevel1 => 'Pessimo';

  @override
  String get checkInLevel2 => 'Scarso';

  @override
  String get checkInLevel3 => 'Ok';

  @override
  String get checkInLevel4 => 'Bene';

  @override
  String get checkInLevel5 => 'Ottimo';

  @override
  String get checkInSetting => 'Sonno ed energia';

  @override
  String get checkInSettingHint => 'Chiedi alla fine di ogni allenamento';

  @override
  String get readinessTitle => 'Sonno ed energia';

  @override
  String get readinessWaiting => 'Continua a valutare gli allenamenti';

  @override
  String get readinessWaitingHint =>
      'Dopo qualche giorno buono e cattivo vedrai come cambiano i tuoi carichi.';

  @override
  String readinessSleepLess(int n) {
    return 'Nei giorni con poco sonno sollevi il $n% in meno';
  }

  @override
  String readinessSleepMore(int n) {
    return 'Curioso: nei giorni con poco sonno sollevi il $n% in più';
  }

  @override
  String get readinessSleepNone => 'Il sonno cambia poco i tuoi carichi';

  @override
  String readinessEnergyLess(int n) {
    return 'Nei giorni con poca energia sollevi il $n% in meno';
  }

  @override
  String readinessEnergyMore(int n) {
    return 'Nei giorni con poca energia sollevi comunque il $n% in più';
  }

  @override
  String get readinessEnergyNone => 'La tua energia cambia poco i tuoi carichi';

  @override
  String get readinessHint => 'Confronta ogni 1RM stimato con il tuo migliore dei 90 giorni precedenti.';

  @override
  String get readinessLast30 => 'Media degli ultimi 30 giorni';

  @override
  String get kindSport => 'Sport';

  @override
  String get clearWorkouts => 'Elimina solo gli allenamenti';

  @override
  String get clearWorkoutsNone => 'Non ci sono allenamenti da eliminare';

  @override
  String clearWorkoutsTitle(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Eliminare $n allenamenti?',
      one: 'Eliminare 1 allenamento?',
    );
    return '$_temp0';
  }

  @override
  String get clearWorkoutsBody =>
      'Se ne vanno storico, record e medaglie. Restano routine, esercizi, foto, misure, nutrizione e impostazioni. Esporta prima un backup se vuoi poterli recuperare.';

  @override
  String get clearWorkoutsConfirm => 'Elimina allenamenti';

  @override
  String get clearWorkoutsDone => 'Allenamenti eliminati';

  @override
  String get reportTitle => 'Report';

  @override
  String get reportHint => 'Scegli le date e condividilo in PDF o CSV';

  @override
  String get reportCustom => 'Altro';

  @override
  String get reportPickRange => 'Scegli le date';

  @override
  String get reportEmpty => 'Niente registrato tra queste date.';

  @override
  String get reportKicker => 'REPORT DI ALLENAMENTO';

  @override
  String reportDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n giorni', one: '1 giorno');
    return '$_temp0';
  }

  @override
  String get reportWorkouts => 'ALLENAMENTI';

  @override
  String get reportPerWeek => 'A SETTIMANA';

  @override
  String get reportHours => 'ORE';

  @override
  String get reportVsPrev => 'Le percentuali confrontano con lo stesso numero di giorni subito prima.';

  @override
  String get reportRecords => 'Nuovi record';

  @override
  String get reportLifts => 'Esercizi';

  @override
  String get reportSessionsCol => 'GIORNI';

  @override
  String get reportBestCol => 'MIGLIOR 1RM';

  @override
  String get reportChangeCol => 'VARIAZIONE';

  @override
  String get reportBestHint =>
      'Il miglior 1RM è stimato dalle tue serie. La variazione confronta il primo e l’ultimo giorno dell’esercizio in questo report.';

  @override
  String get reportMuscles => 'Serie per muscolo';

  @override
  String get reportBody => 'Corpo e recupero';

  @override
  String reportFood(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nutrizione · media di $n giorni',
      one: 'Nutrizione · media di 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String reportRecordsLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n nuovi record',
      one: '1 nuovo record',
    );
    return '$_temp0';
  }

  @override
  String reportLiftsLine(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n esercizi', one: '1 esercizio');
    return '$_temp0';
  }

  @override
  String reportFoodLine(String kcal, int protein, int days) {
    return '$kcal e $protein g di proteine al giorno · $days giorni registrati';
  }

  @override
  String get reportSharePdf => 'Condividi PDF';

  @override
  String get reportShareCsv => 'Esporta CSV';

  @override
  String get reportChooseCsv => 'Scegli quali file CSV condividere.';

  @override
  String get reportWeighIns => 'Pesate';

  @override
  String get reportSessionDetails => 'Dettagli delle sessioni';

  @override
  String get reportShareCsvBoth => 'Esporta CSV (allenamenti e nutrizione)';

  @override
  String fastMinutes(int n) {
    return '$n min';
  }

  @override
  String fastHours(int n) {
    return '$n h';
  }

  @override
  String fastHoursMinutes(int h, int m) {
    return '$h h $m min';
  }

  @override
  String get fastTracker => 'Digiuno intermittente';

  @override
  String fastTitle(int fast, int eat) {
    return 'Digiuno $fast:$eat';
  }

  @override
  String get fastOptions => 'Opzioni digiuno';

  @override
  String get fastWindowOpen => 'Finestra dei pasti aperta';

  @override
  String get fastLeft => 'Rimanente';

  @override
  String get fastDoneLabel => 'Obiettivo raggiunto';

  @override
  String get fastIdle => 'Avvialo dopo l\'ultimo pasto';

  @override
  String fastLast(String time) {
    return 'Ultimo digiuno: $time';
  }

  @override
  String fastStreak(int n) {
    return '$n di fila';
  }

  @override
  String fastReached(String time) {
    return '$time oltre il tuo obiettivo';
  }

  @override
  String fastEndsAt(String time) {
    return 'Finisce alle $time';
  }

  @override
  String fastSince(String time) {
    return 'Dalle $time';
  }

  @override
  String get fastStartedAt => 'Quando hai iniziato il digiuno?';

  @override
  String get fastStart => 'Inizia digiuno';

  @override
  String fastFromMeal(String time) {
    return 'Dalle $time';
  }

  @override
  String get fastEnd => 'Termina digiuno';

  @override
  String get fastCancel => 'Annulla questo digiuno';

  @override
  String get fastPlan => 'Piano di digiuno';

  @override
  String get fastPlanHint => 'Ore di digiuno : ore per mangiare';

  @override
  String get fastThisWeek => 'Ultimi 7 giorni';

  @override
  String get fastCount => 'Digiuni';

  @override
  String get fastReachedCount => 'Raggiunti';

  @override
  String get fastAverage => 'Media';

  @override
  String get fastHistory => 'Digiuni recenti';

  @override
  String get notifFastLiveChannel => 'Digiuno in corso';

  @override
  String get notifFastLiveChannelWhy => 'Un conto alla rovescia discreto mentre digiuni.';

  @override
  String get notifFastChannel => 'Digiuno';

  @override
  String get notifFastChannelWhy => 'Ti avvisa quando il digiuno è finito.';

  @override
  String get notifFastLiveTitle => 'Digiuno';

  @override
  String notifFastLiveBody(String time) {
    return 'La finestra dei pasti si apre alle $time';
  }

  @override
  String get notifFastDoneTitle => 'Digiuno completato';

  @override
  String notifFastDoneBody(int n) {
    return '$n ore. La finestra dei pasti è aperta.';
  }

  @override
  String get newExerciseHint => 'Serve solo il nome. Il resto aiuta, ma puoi aggiungerlo dopo.';

  @override
  String get supportThanksTitle => 'Grazie di essere qui 🤍';

  @override
  String get supportThanksBody =>
      'Jesselicious è gratis e lo sarà sempre, senza pubblicità e niente di nascosto.\n\nSe ti aiuta ad allenarti, offrirmi un caffè mi rallegra la giornata ☕\nE se non puoi, nessun problema: anche una stella su GitHub ⭐';

  @override
  String get perfSetting => 'Prestazioni';

  @override
  String get perfSheetHint => 'Quanto del tuo telefono usa Jesselicious. Puoi cambiare ogni parte qui sotto.';

  @override
  String get perfLite => 'Risparmio';

  @override
  String get perfLiteHint => 'Senza sfocatura e con movimenti più calmi. Per i telefoni che faticano.';

  @override
  String get perfBalanced => 'Bilanciato';

  @override
  String get perfBalancedHint => 'Sfocatura e animazioni senza scaricare la batteria.';

  @override
  String get perfMax => 'Massimo';

  @override
  String perfMaxHint(int hz) {
    return 'Sfocatura più fine e schermo a $hz Hz. Per telefoni di fascia alta.';
  }

  @override
  String get perfMaxHintNoHz => 'Sfocatura più fine ovunque. Per telefoni di fascia alta.';

  @override
  String get perfCustom => 'Personalizzato';

  @override
  String get perfTweak => 'Regolazione fine';

  @override
  String get perfFine => 'Sfocatura fine';

  @override
  String get perfFineHint => 'Bordi più morbidi e uno sfondo più nitido dietro i pannelli';

  @override
  String perfHz(int hz) {
    return 'Schermo a $hz Hz';
  }

  @override
  String get perfHzHint => 'Tutto scorre più fluido, con un po\' più di batteria';

  @override
  String get lowEndLiteBody =>
      'La modalità Risparmio (senza sfocatura, movimenti più calmi) andrà più fluida. Puoi cambiarla in Impostazioni → Generale → Prestazioni.';

  @override
  String get lowEndLiteOn => 'Attiva Risparmio';

  @override
  String get dayOffHint => 'La tua serie e il promemoria lasciano stare questo giorno';

  @override
  String get dayOffTrained => 'Mi sono allenato, solo non l\'ho registrato';

  @override
  String get dayOffSick => 'Malattia';

  @override
  String get dayOffTravel => 'Viaggio';

  @override
  String get dayOffInjury => 'Infortunio';

  @override
  String get dayOffRest => 'Riposo';

  @override
  String get altsTitle => 'Alternative';

  @override
  String get altsHint => 'Se la macchina è occupata';

  @override
  String altsPickHint(int count) {
    return 'Scegline fino a $count. Se la macchina è occupata, cambi con un tocco.';
  }

  @override
  String get placeDumbbells => 'Manubri';

  @override
  String get dumbbellsHint =>
      'Il peso di un manubrio. La progressione e i tasti + e − cadranno solo su questi valori qui.';

  @override
  String get dumbbellOther => 'Altro peso';

  @override
  String get tuneTitle => 'Volume di oggi';

  @override
  String get tuneHint => 'Dimmi come si è sentito ogni muscolo e regolo le serie per la prossima volta.';

  @override
  String get tuneLess => 'Troppo poco';

  @override
  String get tuneRight => 'Giusto';

  @override
  String get tuneMore => 'Troppo';

  @override
  String tuneNext(String sets, String name) {
    return 'La prossima volta: $sets di $name';
  }

  @override
  String get tuneSame => 'Uguale la prossima volta';

  @override
  String get tuneSetting => 'Regola le serie per muscolo';

  @override
  String get tuneSettingHint => 'Dopo una routine, valuta ogni muscolo e le serie si regolano';

  @override
  String insightLoad(int pct) {
    return '$pct % di serie in più rispetto alla tua settimana abituale. Occhio al recupero.';
  }

  @override
  String insightMuscle(String muscle, int days) {
    return '$muscle: fermo da $days giorni.';
  }

  @override
  String insightPushHeavy(int a, int b) {
    return 'Spingi più di quanto tiri: $a serie contro $b in quattro settimane.';
  }

  @override
  String insightPullHeavy(int a, int b) {
    return 'Tiri più di quanto spingi: $a serie contro $b in quattro settimane.';
  }

  @override
  String insightStronger(String name, int pct) {
    return '$name: $pct % più forte del mese scorso.';
  }

  @override
  String recapPull(String month) {
    return 'Continua a tirare per vedere il tuo $month';
  }

  @override
  String get recapRelease => 'Lascia';

  @override
  String recapHi(String name) {
    return 'Ciao, $name';
  }

  @override
  String recapReady(String month) {
    return 'Vediamo cosa hai fatto a $month?';
  }

  @override
  String get recapGo => 'Andiamo';

  @override
  String recapEmpty(String month) {
    return 'Ancora nessun allenamento a $month. Il primo sblocca tutto.';
  }

  @override
  String get recapClose => 'Chiudi';

  @override
  String get recapShare => 'Condividi';

  @override
  String get recapWorkoutsKicker => 'Questo mese hai fatto';

  @override
  String recapWorkouts(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'allenamenti', one: 'allenamento');
    return '$_temp0';
  }

  @override
  String recapDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'In $n giorni diversi',
      one: 'In un solo giorno',
    );
    return '$_temp0';
  }

  @override
  String get recapTimeKicker => 'Tempo sotto il bilanciere';

  @override
  String recapLongest(String time, String date) {
    return 'Sessione più lunga: $time, il $date';
  }

  @override
  String get recapVolumeKicker => 'Hai sollevato';

  @override
  String recapCars(int n, String count) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Come sollevare $count auto',
      one: 'Come sollevare un\'auto',
    );
    return '$_temp0';
  }

  @override
  String recapTop(String name, String volume) {
    return 'Il più: $name, $volume';
  }

  @override
  String get recapMuscleKicker => 'Muscolo del mese';

  @override
  String get recapRecordsKicker => 'Nuovi record';

  @override
  String recapNoRecords(int n) {
    return 'Niente record stavolta, ma $n serie in più nel conto.';
  }

  @override
  String get recapHabitKicker => 'Il tuo momento';

  @override
  String recapHabitStart(String time) {
    return 'Di solito inizi alle $time';
  }

  @override
  String get recapShareKicker => 'Il tuo mese, pronto da condividere';

  @override
  String get recapTickWorkouts => 'Allenamenti';

  @override
  String get recapTickTime => 'Tempo';

  @override
  String get recapTickVolume => 'Carico';

  @override
  String get recapTickRecords => 'Record';

  @override
  String recapAvg(int n) {
    return '$n min ad allenamento in media';
  }

  @override
  String get recapLiftKicker => 'Esercizio del mese';

  @override
  String get recapBest => 'Migliore';

  @override
  String get recapTimes => 'Giorni';

  @override
  String get recapDaysLabel => 'Giorni';

  @override
  String get recapAvgLabel => 'Media';

  @override
  String recapCalendarLine(int workouts, int days) {
    return '$workouts allenamenti in $days giorni';
  }

  @override
  String get recapFavLabel => 'Il tuo giorno';

  @override
  String get recapWatermark => 'diario di palestra gratis';

  @override
  String get recapTickSteps => 'Passi';

  @override
  String get recapTickFood => 'Cibo';

  @override
  String get recapCardioKicker => 'Cardio';

  @override
  String recapCardioTime(int minutes, int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n allenamenti',
      one: 'un allenamento',
    );
    return '$minutes min in $_temp0';
  }

  @override
  String recapCardioCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n allenamenti cardio',
      one: 'Un allenamento cardio',
    );
    return '$_temp0';
  }

  @override
  String recapCardioTop(String name) {
    return 'Il tuo preferito: $name';
  }

  @override
  String get recapStepsKicker => 'Hai camminato';

  @override
  String get recapStepsWord => 'passi';

  @override
  String recapStepsAvg(String value) {
    return '$value al giorno in media';
  }

  @override
  String recapStepsBest(String value, String date) {
    return 'Giorno migliore: $value, $date';
  }

  @override
  String get recapFoodKicker => 'Nel tuo piatto';

  @override
  String get recapLiftRest => 'Subito dietro';

  @override
  String recapSameAs(String month) {
    return 'Come a $month';
  }

  @override
  String recapMoreThan(String value, String month) {
    return '$value in più che a $month';
  }

  @override
  String recapLessThan(String value, String month) {
    return '$value in meno che a $month';
  }

  @override
  String get recapTickMedals => 'Medaglie';

  @override
  String get recapTickSleep => 'Sonno';

  @override
  String get recapMedalsKicker => 'Medaglie vinte';

  @override
  String recapMedalsMore(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'E altre $n', one: 'E un\'altra');
    return '$_temp0';
  }

  @override
  String get recapSleepKicker => 'Hai dormito';

  @override
  String get recapSleepAvg => 'a notte in media';

  @override
  String recapSleepBest(String value, String date) {
    return 'Notte migliore: $value, $date';
  }

  @override
  String get recapCardSummary => 'Riepilogo';

  @override
  String get recapCardCalendar => 'Calendario';

  @override
  String get recapCardLift => 'Esercizio';

  @override
  String get recapPeakKicker => 'La tua sessione più dura';

  @override
  String get recapTickPeak => 'Sessione';

  @override
  String get recapFreshKicker => 'Prima volta questo mese';

  @override
  String recapFresh(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'esercizi nuovi',
      one: 'esercizio nuovo',
    );
    return '$_temp0';
  }

  @override
  String get recapTickFresh => 'Nuovo';

  @override
  String recapStreak(int n) {
    return '$n giorni di fila, la tua serie più lunga';
  }

  @override
  String recapYearAgo(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n allenamenti',
      one: '1 allenamento',
    );
    return 'Un anno fa: $_temp0';
  }

  @override
  String recapForgot(String muscle) {
    return 'Dimenticato questo mese: $muscle';
  }

  @override
  String recapFoodProtein(int goal) {
    return 'di proteine al giorno · obiettivo $goal g';
  }

  @override
  String recapFoodStarDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Nel tuo piatto $n giorni',
      one: 'Nel tuo piatto 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String get recapFoodProteinLabel => 'Proteine · g/giorno';

  @override
  String get recapFoodGoalDays => 'Obiettivo raggiunto';

  @override
  String get recapFoodWaterLabel => 'Acqua/giorno';

  @override
  String recapFoodTimes(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n giorni', one: '1 giorno');
    return '$_temp0';
  }

  @override
  String get recapFoodStarKicker => 'Il tuo cibo del mese';

  @override
  String get onbSpeedTitle => 'Perché vada fluido';

  @override
  String get onbSpeedWhy =>
      'Il tuo telefono sembra fare fatica. Disattiva queste cose e tutto scorrerà meglio: provale e guarda l\'anteprima.';

  @override
  String get onbSpeedMotion => 'Animazioni';

  @override
  String get onbSpeedBlurHint => 'Vetro smerigliato dietro pannelli e barre';

  @override
  String get onbSpeedMotionHint => 'Schermate e pannelli che scorrono';

  @override
  String get onbSpeedLater => 'Puoi cambiarlo quando vuoi in Impostazioni › Generale › Prestazioni.';

  @override
  String get notifSoundSetting => 'Suoni delle notifiche';

  @override
  String get notifSoundRowHint => 'Come suona ogni tipo di promemoria';

  @override
  String get notifSoundHint =>
      'Scegli un suono per ogni tipo di promemoria. Dal telefono apre i suoni del tuo telefono, e sulla maggior parte dei telefoni lì puoi aggiungere una tua canzone.';

  @override
  String get notifSoundTrain => 'Allenamenti';

  @override
  String get notifSoundFood => 'Cibo, integratori e digiuno';

  @override
  String get notifSoundOther => 'Foto e misure';

  @override
  String get notifSoundNormal => 'Normale';

  @override
  String get notifSoundPhone => 'Dal telefono';

  @override
  String get notifSoundSilent => 'Silenzioso';

  @override
  String get notifSoundPhoneHint => 'Toccane uno per sentirlo. Si salva subito.';

  @override
  String get notifSoundMore => 'Altro file…';

  @override
  String get notifSoundChange => 'Cambia';

  @override
  String get workoutNoteAdd => 'Nota fissata: sedile, presa, macchina…';

  @override
  String get autoProgressSetting => 'Progressione automatica';

  @override
  String get autoProgressRowHint => 'Cosa suggerisce per la prossima volta';

  @override
  String get autoProgressOff => 'Disattivata';

  @override
  String get autoProgressWeight => 'Aggiungi peso';

  @override
  String get autoProgressReps => 'Aggiungi ripetizioni';

  @override
  String get autoProgressHint =>
      'Quando inizi un allenamento, Jesselicious compila il passo successivo per ogni esercizio. Con Aggiungi ripetizioni aggiungi una ripetizione per serie fino a 12, poi il peso sale e riparti da 8. Puoi comunque regolare ogni esercizio nella sua pagina.';

  @override
  String get noteFolders => 'Cartelle';

  @override
  String get noteFolderNew => 'Nuova cartella';

  @override
  String get noteFolderEdit => 'Modifica cartella';

  @override
  String get noteFolderName => 'Nome della cartella';

  @override
  String get noteFolderLabel => 'Cartella';

  @override
  String get noteFolderNone => 'Nessuna cartella';

  @override
  String get noteFolderDelete => 'Eliminare la cartella?';

  @override
  String get noteFolderDeleteBody => 'Le note restano: escono soltanto dalla cartella.';

  @override
  String get foodArchivedToast => 'Alimento archiviato';

  @override
  String get planArchivedToast => 'Piano archiviato';

  @override
  String get suppArchivedToast => 'Integratore archiviato';

  @override
  String get voiceSetting => 'Voce di allenamento';

  @override
  String get voiceSettingHint =>
      'Annuncia la prossima serie e fa il conto alla rovescia di fine recupero, con la voce del telefono';

  @override
  String get voiceHello => 'Voce attiva';

  @override
  String voiceRest(String time) {
    return 'Recupero $time.';
  }

  @override
  String voiceNext(String name, String load) {
    return 'Prossimo: $name, $load.';
  }

  @override
  String voiceLoad(int reps, String weight) {
    return '$reps ripetizioni con $weight';
  }

  @override
  String voiceReps(int reps) {
    return '$reps ripetizioni';
  }

  @override
  String get voiceGo => 'Andiamo!';

  @override
  String get deloadSetting => 'Settimana di scarico';

  @override
  String get deloadOff => 'Mai';

  @override
  String deloadEvery(int weeks) {
    return 'Ogni $weeks settimane';
  }

  @override
  String get deloadHint =>
      'Ogni tot settimane, una più facile per recuperare: metà delle serie e il 10 % di peso in meno. Quella settimana non conta per la progressione.';

  @override
  String get deloadRowHint => 'Una settimana leggera ogni tanto';

  @override
  String get deloadNow => 'Settimana di scarico';

  @override
  String get deloadNowHint => 'Oggi, metà delle serie e il 10 % di peso in meno';

  @override
  String deloadIn(int weeks) {
    String _temp0 = intl.Intl.pluralLogic(
      weeks,
      locale: localeName,
      other: 'Tra $weeks settimane',
      one: 'La prossima settimana',
      zero: 'Questa settimana',
    );
    return '$_temp0';
  }

  @override
  String get deloadSkip => 'Allenati come sempre';

  @override
  String get voiceSheetTitle => 'Come funziona la voce';

  @override
  String get voicePointRest => 'Quando segni una serie, ti dice il tempo di recupero e cosa viene dopo.';

  @override
  String get voicePointCount => 'Conta 3, 2, 1 alla fine del recupero e ti richiama.';

  @override
  String get voicePointPhone => 'Usa la voce del tuo telefono e suona sopra la tua musica.';

  @override
  String get voiceTry => 'Prova la voce';

  @override
  String get voiceNoEngine => 'Il tuo telefono non ha un motore vocale attivo.';

  @override
  String get voiceNoLang =>
      'Manca la voce della tua lingua. Scaricala nelle impostazioni vocali del telefono.';

  @override
  String get voiceOpenSettings => 'Impostazioni voce';

  @override
  String voiceMinutes(int count) {
    String _temp0 = intl.Intl.pluralLogic(count, locale: localeName, other: '$count minuti', one: '1 minuto');
    return '$_temp0';
  }

  @override
  String voiceSeconds(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count secondi',
      one: '1 secondo',
    );
    return '$_temp0';
  }

  @override
  String get voiceAnd => 'e';

  @override
  String get repRecordsTitle => 'Miglior peso per ripetizioni';

  @override
  String suppUnitCapsule(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'capsule', one: 'capsula');
    return '$_temp0';
  }

  @override
  String suppUnitPill(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'compresse', one: 'compressa');
    return '$_temp0';
  }

  @override
  String suppUnitScoop(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'misurini', one: 'misurino');
    return '$_temp0';
  }

  @override
  String suppUnitDrop(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'gocce', one: 'goccia');
    return '$_temp0';
  }

  @override
  String suppUnitServing(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: 'porzioni', one: 'porzione');
    return '$_temp0';
  }

  @override
  String get suppUnitIu => 'UI';

  @override
  String get suppLeft => 'Rimanenti';

  @override
  String get suppLeftHint => 'Facoltativo';

  @override
  String suppLeftFor(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Basta per $n giorni',
      one: 'Basta per 1 giorno',
    );
    return '$_temp0';
  }

  @override
  String suppForDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n giorni', one: '1 giorno');
    return '$_temp0';
  }

  @override
  String get suppRanOut => 'Finito';

  @override
  String get lightSession => 'Sessione leggera';

  @override
  String get lightSessionHint =>
      'Salvata nella cronologia e nelle statistiche, ma non cambia i tuoi prossimi obiettivi.';

  @override
  String get lightSessionNote => 'Non conta per la progressione';

  @override
  String get lightSessionOff => 'Disattiva';

  @override
  String get eachSideRepsHint =>
      'Registra a parte le ripetizioni a sinistra e a destra. La progressione segue il lato più debole.';

  @override
  String get repsLeftCol => 'REPS SX';

  @override
  String get repsRightCol => 'REPS DX';

  @override
  String get repsLeftTitle => 'REPS SINISTRA';

  @override
  String get repsRightTitle => 'REPS DESTRA';

  @override
  String sidesReps(int l, int r) {
    return 'S$l D$r';
  }

  @override
  String get progSchemeTitle => 'Progressione del peso';

  @override
  String get groupMoveUp => 'Sposta il gruppo su';

  @override
  String get groupMoveDown => 'Sposta il gruppo giù';

  @override
  String get mealAiRow => 'Chiedi a un\'IA';

  @override
  String get mealAiRowHint => 'Copia una richiesta, incolla la risposta';

  @override
  String get mealAiTitle => 'Pasti con l\'IA';

  @override
  String get mealAiSubtitle =>
      'Works with your chosen chatbot. You control what data you copy out of the app.';

  @override
  String get mealAiStepAsk => 'Chiedi';

  @override
  String get mealAiStepPaste => 'Incolla';

  @override
  String get mealAiWholeDay => 'Tutto il giorno';

  @override
  String get mealAiTarget => 'Obiettivo';

  @override
  String mealAiLeft(String kcal, int protein) {
    return 'Oggi ti restano $kcal e $protein g di proteine';
  }

  @override
  String get mealAiStyle => 'I tuoi gusti';

  @override
  String get mealAiTagProtein => 'Ricco di proteine';

  @override
  String get mealAiTagVeggie => 'Vegetariano';

  @override
  String get mealAiTagVegan => 'Vegano';

  @override
  String get mealAiTagNoGluten => 'Senza glutine';

  @override
  String get mealAiTagNoLactose => 'Senza lattosio';

  @override
  String get mealAiTagQuick => 'Veloce';

  @override
  String get mealAiTagNoCook => 'Senza cottura';

  @override
  String get mealAiTagCheap => 'Economico';

  @override
  String get mealAiNotesHint => 'Ho in casa… Non mi piace… allergie…';

  @override
  String get mealAiOptions => 'Opzioni';

  @override
  String get mealAiCopy => 'Copia richiesta';

  @override
  String get mealAiCopied => 'Richiesta copiata';

  @override
  String get mealAiCopiedHint => 'Incollala nella tua IA e torna qui con la risposta';

  @override
  String get mealAiShowText => 'Vedi la richiesta';

  @override
  String get mealAiHideText => 'Nascondi la richiesta';

  @override
  String get mealAiPasteHint => 'Incolla qui la risposta dell\'IA';

  @override
  String get mealAiReview => 'Controlla la risposta';

  @override
  String get mealAiUnreadable => 'Non ho trovato nessun alimento in quel testo';

  @override
  String get mealAiUnreadableHint =>
      'Chiedi all\'IA di mandare solo il JSON, in un unico blocco di codice, nel formato della richiesta.';

  @override
  String get mealAiCopyFix => 'Copia quella frase';

  @override
  String mealAiOption(int n) {
    return 'Opzione $n';
  }

  @override
  String mealAiAddTo(String meal) {
    return 'Aggiungi a $meal';
  }

  @override
  String get mealAiAddDay => 'Aggiungi a oggi';

  @override
  String get mealAiAddPick => 'Aggiungi';

  @override
  String mealAiAdded(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n alimenti aggiunti',
      one: '1 alimento aggiunto',
    );
    return '$_temp0';
  }

  @override
  String get mealAiSaveRecipe => 'Salva come ricetta';

  @override
  String get mealAiSavePlan => 'Salva come piano';

  @override
  String get mealAiRecipeSaved => 'Ricetta salvata';

  @override
  String get mealAiPlanSaved => 'Piano salvato';

  @override
  String get mealAiFlagEstimated => 'Stimato dall\'IA';

  @override
  String get mealAiFlagAdjusted => 'Calorie corrette in base ai macro';

  @override
  String get mealAiFlagDoubtful => 'I conti non tornano, controlla';

  @override
  String get mealAiFlagNoValues => 'Nessun valore nutrizionale';

  @override
  String get mealAiFlagNoAmount => 'Nessuna quantità indicata';

  @override
  String get mealAiTruncated => 'La risposta sembra tagliata. Ho tenuto gli alimenti completi.';

  @override
  String get mealAiAmount => 'Quantità';

  @override
  String mealAiTargetLine(String kcal) {
    return 'Obiettivo $kcal';
  }

  @override
  String get mealAiNothingChosen => 'Attiva almeno un alimento';

  @override
  String get cholesterolLabel => 'Colesterolo';

  @override
  String get mealAiFlagMatched => 'Uguale a un alimento che hai salvato';

  @override
  String get mealAiNotSame => 'Non è lo stesso';

  @override
  String get homeOrderRow => 'Ordine delle sezioni';

  @override
  String get homeOrderHint => 'Tieni premuto e trascina per cambiare l\'ordine della Home.';

  @override
  String get homeOrderFolders => 'Scorciatoie';

  @override
  String get equipNew => 'Nuovo';

  @override
  String get equipNewTitle => 'Nuova attrezzatura';

  @override
  String get equipNewHint => 'es. Cintura da sollevamento';

  @override
  String get homeOrderWeekdays => 'Spunte della settimana';

  @override
  String get repsMaxTitle => 'Ripetizioni fino a';

  @override
  String get repsRangeHint => 'Tieni premute le ripetizioni per impostare un intervallo come 8-12.';

  @override
  String get repsRangeClear => 'Togli l\'intervallo';

  @override
  String get noteLinksLabel => 'LINK';

  @override
  String get noteLinkAdd => 'Aggiungi link';

  @override
  String get noteLinkEdit => 'Modifica link';

  @override
  String get noteLinkNameHint => 'Nome';

  @override
  String get noteLinkUrlHint => 'Indirizzo web';

  @override
  String get noteLinkInvalid => 'Quell\'indirizzo non sembra corretto';

  @override
  String get changeRest => 'Recupero tra esercizi';

  @override
  String get changeRestHint => 'Dopo l\'ultima serie, prima dell\'esercizio successivo';

  @override
  String get notifSuppTake => 'Preso';

  @override
  String get sideRest => 'Recupero tra i lati';

  @override
  String get sideRestHint => 'Esercizi per lato: la prima ✓ chiude un lato';

  @override
  String get gfxCompat => 'Grafica compatibile';

  @override
  String get gfxCompatHint =>
      'Per i telefoni in cui le lettere si vedono rotte. La sfocatura resta, qualche effetto diventa più semplice';

  @override
  String get gfxRestartTitle => 'Riavviare Jesselicious?';

  @override
  String get gfxRestartBody =>
      'Si chiude e si riapre per cambiare il modo in cui disegna lo schermo. Non perdi nulla di quello che hai salvato.';

  @override
  String get gfxRestart => 'Riavvia';

  @override
  String get webSynced => 'Aggiornato con le modifiche di un altro dispositivo';

  @override
  String get webSyncedPhone => 'Sono arrivate le modifiche del tuo telefono';

  @override
  String get webWelcomeBlurb => 'Tutto resta sul tuo server. Niente account, niente cloud, niente da pagare.';

  @override
  String get webOwnServer => 'Il tuo server, le tue regole';

  @override
  String get webOwnServerWhy =>
      'Core data lives where you run the server. Connected services are used only when you enable them.';

  @override
  String get webServerSaved => 'Salvato sul tuo server';

  @override
  String get webServerOffline => 'Impossibile raggiungere il tuo server';

  @override
  String get webServerLocal => 'Salvato in questo browser';

  @override
  String get webServerTitle => 'Il tuo server';

  @override
  String webPhoneLast(String date) {
    return 'Ultima copia dal tuo telefono: $date';
  }

  @override
  String get webPhoneNone => 'Ancora nessuna copia dal tuo telefono';

  @override
  String get webPhoneScan => 'Prendi dal telefono';

  @override
  String get webPhoneExport => 'Manda al telefono';

  @override
  String get webPhoneExportDone =>
      'Lasciato nella cartella condivisa. Il telefono lo prende quando sincronizza';

  @override
  String get webPhoneImported => 'Sono arrivate le modifiche del tuo telefono';

  @override
  String get webPhoneNothing => 'Niente di nuovo dal tuo telefono';

  @override
  String get webPhoneHow =>
      'Attiva sul telefono il backup automatico in una cartella che sincronizzi con Syncthing. Il server e il telefono si prendono da soli le modifiche dell\'altro, e unire non cancella mai nulla.';

  @override
  String get webPhoneGuide => 'Come configurarlo';

  @override
  String get webSignOut => 'Esci';

  @override
  String get wearSyncTitle => 'Telefono';

  @override
  String get wearSyncNever => 'Non ancora sincronizzato';

  @override
  String wearSyncLast(String when) {
    return 'Sincronizzato il $when';
  }

  @override
  String wearSyncWaiting(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n allenamenti in attesa di andare al telefono',
      one: '1 allenamento in attesa di andare al telefono',
    );
    return '$_temp0';
  }

  @override
  String get wearSyncNow => 'Sincronizza ora';

  @override
  String get wearSyncHow =>
      'Sul telefono attiva Impostazioni › Orologio Wear OS e apri Jesselicious su entrambi.';

  @override
  String get routinesOrder => 'Riordina le routine';

  @override
  String get routinesOrderHint => 'Trascina per cambiare l’ordine in cui appaiono.';

  @override
  String get webPhoneOff => 'La sincronizzazione con il telefono è disattivata su questo server';

  @override
  String get toolGroupBody => 'Corpo';

  @override
  String get toolNameProtein => 'Proteine';

  @override
  String get toolTitleProtein => 'Proteine al giorno';

  @override
  String get toolDescProtein => 'Quante proteine al giorno';

  @override
  String get toolHintProtein => 'Grammi al giorno, divisi tra i pasti';

  @override
  String get proteinGoalLabel => 'Obiettivo';

  @override
  String get proteinExplain =>
      'Basato sull\'intervallo su cui concorda la maggior parte degli studi per chi si allena: di più quando perdi peso, per mantenere il muscolo. Superarlo è sicuro, aggiunge solo poco.';

  @override
  String get toolNameWater => 'Acqua';

  @override
  String get toolTitleWater => 'Acqua al giorno';

  @override
  String get toolDescWater => 'Quanto bere al giorno';

  @override
  String get toolHintWater => 'Litri al giorno, cibo compreso';

  @override
  String get waterTrainingLabel => 'Allenamento al giorno';

  @override
  String get waterExplain =>
      'Circa 35 ml per chilo di peso corporeo, più un po\' per ogni minuto di allenamento. Bevi di più nei giorni caldi.';

  @override
  String get autoBackupSync => 'Sincronizza ora';

  @override
  String get autoBackupMerged => 'Sono arrivate le modifiche dei tuoi altri dispositivi';

  @override
  String get autoBackupSyncHint =>
      'Condividi questa cartella con Syncthing e ogni dispositivo prende quello che gli altri lasciano qui. Unire non cancella mai nulla.';

  @override
  String get webPhoneFolder => 'Cartella condivisa';

  @override
  String get webPhoneFolderHow =>
      'Si sceglie quando installi il server. Per cambiarla, imposta GYMMANE_SYNC nel file .env del server e riavvialo.';

  @override
  String get webPhoneOffHow => 'Per attivarla, togli GYMMANE_SYNC=off dal file .env del server e riavvialo.';

  @override
  String webPhoneDevices(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n telefoni sincronizzati',
      one: '1 telefono sincronizzato',
      zero: 'Nessun telefono ha ancora sincronizzato',
    );
    return '$_temp0';
  }

  @override
  String webPhoneError(String error) {
    return 'Impossibile leggere la cartella: $error';
  }

  @override
  String get duplicateExercise => 'Duplica';

  @override
  String exerciseCopyName(String name) {
    return '$name (copia)';
  }

  @override
  String get foodAiRow => 'Compila con l\'IA';

  @override
  String get foodAiRowHint => 'Da un\'etichetta, uno screenshot o un link';

  @override
  String get foodAiTitle => 'Alimento con l\'IA';

  @override
  String get foodAiHow =>
      'Copia la richiesta e incollala in un chatbot insieme a una foto dell\'etichetta nutrizionale, a uno screenshot del prodotto o a un link. Poi incolla qui la risposta.';

  @override
  String get foodAiCheck =>
      'Il modulo si compila da solo. Controlla i valori sull\'etichetta prima di salvare.';

  @override
  String get foodAiFill => 'Compila i dati dell\'alimento';

  @override
  String get foodAiFilled => 'Dati dell\'alimento compilati';

  @override
  String get foodAiFilledHint => 'Controlla i valori prima di salvare';

  @override
  String get fastAdd => 'Aggiungi un digiuno precedente';

  @override
  String get fastAddTitle => 'Aggiungi un digiuno';

  @override
  String get fastEditTitle => 'Modifica il digiuno';

  @override
  String get fastStartRow => 'Inizio';

  @override
  String get fastEndRow => 'Fine';

  @override
  String get fastEndedAt => 'Quando hai terminato il digiuno?';

  @override
  String fastLasted(String time) {
    return 'Durata: $time';
  }

  @override
  String get fastErrFuture => 'La fine non può essere nel futuro';

  @override
  String get fastErrOrder => 'La fine deve essere successiva all\'inizio';

  @override
  String get fastErrShort => 'Il digiuno deve durare almeno 10 minuti';

  @override
  String get fastErrOverlap => 'Questo intervallo si sovrappone a un altro digiuno';

  @override
  String get fastSaved => 'Digiuno salvato';

  @override
  String get fastAdjust => 'Modifica';

  @override
  String get keepCounting => 'Continua a contare';

  @override
  String get keepCountingHint => 'Suona al tuo tempo e continua finché non lo fermi';

  @override
  String get holdOvertime => 'Tempo extra';

  @override
  String get pairSetting => 'Coppia di manubri';

  @override
  String get pairSettingHint => 'Registra il peso di uno. Il volume conta entrambi.';

  @override
  String get helpCommon => 'Domande frequenti';

  @override
  String get helpQuestions => 'Domande';

  @override
  String get helpNoResults => 'Nessun risultato. Prova un’altra parola';

  @override
  String get helpLbQ => 'Posso usare le lb per un solo esercizio?';

  @override
  String helpLbA(String option) {
    return 'Sì. Durante l’allenamento apri il menu ⋯ dell’esercizio e scegli «$option».';
  }

  @override
  String get helpSupersetQ => 'Come faccio una superserie?';

  @override
  String get helpSupersetA =>
      'Nell’editor della routine tocca il collegamento tra due esercizi per unirli. Toccalo di nuovo per farne un jump set, con il riposo tra i due.';

  @override
  String get helpRangeQ => 'Come imposto un intervallo di ripetizioni come 8-12?';

  @override
  String get helpRangeA => 'Nell’editor della routine tieni premute le ripetizioni.';

  @override
  String get helpRestQ => 'Ogni esercizio può avere il suo recupero?';

  @override
  String helpRestA(String settings, String rest, String section) {
    return 'Sì: apri l’esercizio › $settings › $rest. Il recupero predefinito è in Impostazioni › $section.';
  }

  @override
  String get helpSidesQ => 'Come registro sinistra e destra separatamente?';

  @override
  String helpSidesA(String settings, String sides) {
    return 'Apri l’esercizio › $settings › $sides.';
  }

  @override
  String get helpPairQ => 'Manubri: ne registro uno o tutti e due?';

  @override
  String helpPairA(String pair) {
    return 'Uno. Attiva «$pair» nelle impostazioni dell’esercizio e il volume conta entrambi.';
  }

  @override
  String get helpKeepQ => 'Una serie a tempo può andare oltre il tempo?';

  @override
  String helpKeepA(String keep) {
    return 'Sì: attiva «$keep» nelle impostazioni dell’esercizio. Suona al tuo tempo e continua a contare finché non lo fermi.';
  }

  @override
  String get helpDayOffQ => 'Come segno un giorno di riposo, malattia o viaggio?';

  @override
  String get helpDayOffA =>
      'Nella Home tieni premuto il giorno nella tua settimana. La serie e il promemoria lo lasciano stare.';

  @override
  String get helpImportQ => 'Posso portare i miei allenamenti da Hevy, Strong o un’altra app?';

  @override
  String helpImportA(String section, String row) {
    return 'Sì: Impostazioni › $section › $row. Legge anche FitNotes, Fitbod, JEFIT, StrongLifts, Liftosaur e Lyfta.';
  }

  @override
  String get helpPhoneQ => 'Come sposto i miei dati su un nuovo telefono?';

  @override
  String helpPhoneA(String section, String import) {
    return 'Esporta una copia in Impostazioni › $section e aprila sul nuovo telefono con «$import».';
  }

  @override
  String get helpSlowQ => 'L’app è lenta sul mio telefono';

  @override
  String helpSlowA(String section, String perf, String lite) {
    return 'Impostazioni › $section › $perf › $lite. Spegne la sfocatura, la parte più pesante.';
  }

  @override
  String get helpPlatesQ => 'Quanti dischi vanno sul bilanciere?';

  @override
  String helpPlatesA(String tool, String places) {
    return 'Usa «$tool» in Strumenti. I dischi e il bilanciere della tua palestra si impostano in «$places».';
  }

  @override
  String get helpRaceQ => 'Come mi confronto con l’ultimo allenamento?';

  @override
  String helpRaceA(String race) {
    return 'Durante l’allenamento tocca la pillola in alto: «$race».';
  }

  @override
  String get helpFastQ => 'Ho dimenticato di terminare il digiuno';

  @override
  String helpFastA(String adjust) {
    return 'Terminalo e tocca «$adjust» nell’avviso, oppure tocca il digiuno nel foglio del digiuno per cambiarne gli orari.';
  }

  @override
  String get helpGo => 'Mostramelo';

  @override
  String get helpHomeOrderQ => 'Posso cambiare l’ordine della Home?';

  @override
  String helpHomeOrderA(String section, String row) {
    return 'Sì: Impostazioni › $section › «$row». Tieni premuto e trascina le sezioni, o spegni quelle che non usi.';
  }

  @override
  String get helpCustomQ => 'Posso creare un esercizio mio?';

  @override
  String helpCustomA(String button) {
    return 'Sì: in Esercizi tocca «$button». Scegli nome, muscoli e attrezzatura, e funziona come tutti gli altri.';
  }

  @override
  String get helpWarmupQ => 'L’app può aggiungere le serie di riscaldamento?';

  @override
  String helpWarmupA(String settings, String warm, String tool) {
    return 'Sì: apri l’esercizio › $settings › «$warm». Per calcolarle a mano usa «$tool» in Strumenti.';
  }

  @override
  String get helpPassQ => 'Posso tenere la tessera della palestra nell’app?';

  @override
  String helpPassA(String row, String section) {
    return 'Sì: «$row» in Impostazioni › $section. Mostra il codice a barre o il QR da scansionare all’ingresso.';
  }

  @override
  String get helpStepsQ => 'Perché non vedo i miei passi?';

  @override
  String helpStepsA(String row, String section) {
    return 'I passi arrivano da Health Connect, incluso da Android 14 in poi. Sui telefoni più vecchi non è disponibile. Se ce l’hai, attiva «$row» in Impostazioni › $section.';
  }

  @override
  String get helpNfcQ => 'Posso iniziare l’allenamento toccando il telefono?';

  @override
  String helpNfcA(String row, String section) {
    return 'Sì, con un adesivo NFC: «$row» in Impostazioni › $section. Attaccalo in palestra e toccarlo apre l’allenamento di oggi.';
  }

  @override
  String get helpCleanQ => 'Come rendo più pulita la schermata Nutrizione?';

  @override
  String helpCleanA(String button) {
    return 'In Nutrizione tocca il pulsante dei controlli in alto («$button») e spegni ciò che non segui.';
  }

  @override
  String alsoWorksMuscles(String muscles) {
    return 'Allena anche $muscles';
  }

  @override
  String get wearSyncAllow => 'Consenti Bluetooth';

  @override
  String get wearSyncSearching => 'Cerco il telefono…';

  @override
  String get wearSyncNotFound => 'Telefono non trovato';

  @override
  String get wearSyncBluetoothOff => 'Il Bluetooth è spento';

  @override
  String get watchRow => 'Orologio Wear OS';

  @override
  String get watchTitle => 'Orologio Wear OS';

  @override
  String get watchSubtitle => 'Le tue routine al polso, i tuoi allenamenti di nuovo sul telefono';

  @override
  String get watchPoint1 => 'Installa Jesselicious sull’orologio';

  @override
  String get watchPoint1Body => 'È la stessa app del telefono. Tocca per vedere la guida all’installazione.';

  @override
  String get watchPoint2 => 'Apri Jesselicious su entrambi';

  @override
  String get watchPoint2Body =>
      'Si sincronizzano da soli tramite il Bluetooth che già collega telefono e orologio. Senza Internet.';

  @override
  String get watchPoint3 => 'Allenati con l’orologio';

  @override
  String get watchPoint3Body =>
      'Quello che fai sull’orologio arriva al telefono la prossima volta che sono aperti tutti e due.';

  @override
  String get watchUse => 'Sincronizza con l’orologio';

  @override
  String get watchUseHint => 'Solo se hai un orologio. Chiede il permesso per il Bluetooth';

  @override
  String get watchTurnOnBluetooth => 'Attiva il Bluetooth';

  @override
  String get watchSyncNow => 'Sincronizza ora';

  @override
  String get watchSearching => 'Cerco l’orologio…';

  @override
  String get watchSearchingHint => 'Apri Jesselicious sull’orologio se non è già aperta.';

  @override
  String get watchBluetoothOff => 'Il Bluetooth è spento.';

  @override
  String get watchNotFound => 'Orologio non trovato. Apri Jesselicious sull’orologio e riprova.';

  @override
  String get watchNever => 'Non ancora sincronizzato.';

  @override
  String watchLast(String when) {
    return 'Sincronizzato il $when.';
  }

  @override
  String watchLastWith(String name, String when) {
    return 'Sincronizzato con $name il $when.';
  }

  @override
  String get watchTip => 'Beta: non ancora provato su tutti gli orologi. Se non funziona, dillo su GitHub.';

  @override
  String get mineralsTracker => 'Ferro e potassio';

  @override
  String get ironLabel => 'Ferro';

  @override
  String get potassiumLabel => 'Potassio';

  @override
  String mineralsCoverage(int known, int total) {
    return 'Oggi $known alimenti su $total riportano i valori di ferro e potassio';
  }

  @override
  String get mineralsHint =>
      'Solo pochi alimenti dell\'elenco riportano i valori di ferro e potassio, quindi il totale include soltanto quelli disponibili. Aggiungi i valori ai tuoi alimenti o compilali con l\'IA.';

  @override
  String get qsRow => 'Riquadri nelle impostazioni rapide';

  @override
  String get qsRowHint => 'L’allenamento di oggi o la tessera della palestra, dal pannello in alto';

  @override
  String get qsTitle => 'Riquadri nelle impostazioni rapide';

  @override
  String get qsSubtitle => 'Abbassa le impostazioni rapide e ci arrivi con un tocco, senza cercare l’app';

  @override
  String get qsToday => 'Allenamento di oggi';

  @override
  String get qsTodayHint => 'Come l’adesivo NFC: apre quello che c’è oggi';

  @override
  String get qsPass => 'Tessera della palestra';

  @override
  String qsPassHint(String name) {
    return 'Apre $name per passarla all’ingresso';
  }

  @override
  String get qsPassNone => 'Aggiungi prima la tessera della palestra';

  @override
  String get qsRest => 'Giorno di riposo';

  @override
  String get qsAdd => 'Aggiungi';

  @override
  String get qsAdded => 'Aggiunto';

  @override
  String get qsManual =>
      'Abbassa le impostazioni rapide, tocca la matita e trascina il riquadro di Jesselicious tra i tuoi.';

  @override
  String get qsPassUse => 'Apri dalle impostazioni rapide';

  @override
  String get qsPassUseHint => 'Il riquadro delle impostazioni rapide apre questa tessera';

  @override
  String get measureAbdomen => 'Addome';

  @override
  String get bfNeckBelow => 'Collo (sotto il pomo d’Adamo)';

  @override
  String get bfAbdomen => 'Addome (all’altezza dell’ombelico)';

  @override
  String get bfWaistNarrow => 'Vita (punto più stretto)';

  @override
  String get bfHipWide => 'Fianchi (punto più largo)';

  @override
  String get measureBp => 'Pressione arteriosa';

  @override
  String get measureLeft => 'Sinistra';

  @override
  String get measureRight => 'Destra';

  @override
  String get measureLeftShort => 'S';

  @override
  String get measureRightShort => 'D';

  @override
  String get measureOneValue => 'Un valore';

  @override
  String get measureNoteHint => 'Nota (facoltativa)';

  @override
  String get bpHigh => 'Sistolica';

  @override
  String get bpLow => 'Diastolica';

  @override
  String get bpPulse => 'Battito';

  @override
  String get bpPulseAdd => '+ Battito';

  @override
  String get autoHold => 'Collega le serie a tempo';

  @override
  String get autoHoldHint => 'Dopo il recupero, la serie a tempo successiva parte da sola';

  @override
  String get recoveryTitle => 'Recupero';

  @override
  String get recoverySettingHint => 'Sauna, freddo e respirazione, separati dall\'allenamento';

  @override
  String get recoveryKindSauna => 'Sauna';

  @override
  String get recoveryKindCold => 'Bagno freddo';

  @override
  String get recoveryKindContrast => 'Contrasto';

  @override
  String get recoveryKindBreath => 'Respirazione';

  @override
  String get recoveryDescSauna => 'Tempo, calore e giri';

  @override
  String get recoveryDescCold => 'Bagno ghiacciato o doccia fredda';

  @override
  String get recoveryDescContrast => 'Caldo e freddo, giro dopo giro';

  @override
  String get recoveryDescBreath => 'Guidata, per rallentare tutto';

  @override
  String get recoveryThisWeek => 'Questa settimana';

  @override
  String get recoveryHeat => 'Caldo';

  @override
  String get recoveryCold => 'Freddo';

  @override
  String get recoveryLog => 'Registra';

  @override
  String get recoveryRecent => 'Ultimi';

  @override
  String get recoveryEmpty =>
      'Ancora niente. Registra una sauna, un bagno freddo o qualche minuto di respirazione: resta separato dai tuoi allenamenti.';

  @override
  String get recoveryMinutes => 'Minuti';

  @override
  String get recoveryTemp => 'Temperatura';

  @override
  String get recoveryRounds => 'Giri';

  @override
  String get recoveryAdd => 'Aggiungi';

  @override
  String get recoveryNoteHint => 'Come ti sei sentito? (facoltativo)';

  @override
  String get recoveryTimer => 'Cronometra';

  @override
  String get recoveryTimerStop => 'Ferma';

  @override
  String get recoveryDeleteTitle => 'Eliminare questa voce?';

  @override
  String recoveryRoundsCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n giri', one: '1 giro');
    return '$_temp0';
  }

  @override
  String recoveryHomeDetail(int min) {
    return '$min min questa settimana';
  }

  @override
  String get breathIn => 'Inspira';

  @override
  String get breathHold => 'Trattieni';

  @override
  String get breathOut => 'Espira';

  @override
  String get breathRest => 'Pausa';

  @override
  String get breathBox => 'Quadrata';

  @override
  String get breathRelax => 'Rilassati';

  @override
  String get breathEven => 'Regolare';

  @override
  String get breathStart => 'Inizia';

  @override
  String get breathAgain => 'Ancora';

  @override
  String get breathDone => 'Fatto';

  @override
  String get mealAiNoData => 'L\'IA ha risposto a parole, senza fornire dati';

  @override
  String get mealAiNoDataHint =>
      'Incolla di nuovo la richiesta completa. Alcuni assistenti non rispondono se non vedono la foto o se il pasto non è chiaro: descrivilo in una frase.';

  @override
  String get mealAiCutOff => 'La risposta è stata interrotta';

  @override
  String get mealAiCutOffHint => 'Chiedi di inviare il resto o di rispondere con meno alimenti.';

  @override
  String get recoveryGoal => 'Obiettivo';

  @override
  String get recoveryRest => 'Pausa';

  @override
  String get recoveryStart => 'Avvia il timer';

  @override
  String get recoveryJustLog => 'Registra senza timer';

  @override
  String recoveryRoundOf(int n, int total) {
    return 'Giro $n di $total';
  }

  @override
  String get recoveryPause => 'Pausa';

  @override
  String get recoveryResume => 'Riprendi';

  @override
  String get recoveryNext => 'Avanti';

  @override
  String get recoveryFinish => 'Termina';

  @override
  String get recoveryOvertime => 'Extra';

  @override
  String get recoveryFeel => 'Come ti sei sentito?';

  @override
  String get recoveryFeelLow => 'Peggio';

  @override
  String get recoveryFeelHigh => 'Meglio';

  @override
  String get recoveryGoalHeat => 'Obiettivo caldo (minuti a settimana)';

  @override
  String get recoveryGoalCold => 'Obiettivo freddo (minuti a settimana)';

  @override
  String recoveryOfGoal(int min) {
    return 'di $min min questa settimana';
  }

  @override
  String recoveryBestCold(String time) {
    return 'Freddo più lungo: $time';
  }

  @override
  String recoveryBestHold(String time) {
    return 'Apnea più lunga: $time';
  }

  @override
  String get recoveryMobility => 'Mobilità e stretching';

  @override
  String get recoveryMobilityHint => 'Apri gli allungamenti nella libreria';

  @override
  String get recoveryTipTitle => 'Prima di iniziare';

  @override
  String get recoveryTipBody =>
      'Bevi acqua, esci se ti gira la testa e non fare mai freddo intenso da solo. Se hai problemi di cuore o di pressione, chiedi prima al medico.';

  @override
  String get recoveryTipOk => 'Ho capito';

  @override
  String get breathRetention => 'Ritenzione';

  @override
  String breathRetentionHow(int breaths, int rounds) {
    return '$breaths respiri profondi, poi espira e trattieni finché è comodo. $rounds giri.';
  }

  @override
  String get breathRetentionSafe => 'Seduto o sdraiato, mai in acqua o alla guida.';

  @override
  String get breathFast => 'Respira a fondo';

  @override
  String get breathHoldOut => 'Espira e trattieni';

  @override
  String get breathRelease => 'Respira';

  @override
  String get breathRecover => 'Inspira e trattieni';

  @override
  String get bodyLoadSetting => 'Conta il tuo peso corporeo';

  @override
  String get bodyLoadSettingHint =>
      'Il volume usa il tuo peso di quel giorno più il carico aggiunto (meno l\'aiuto negli esercizi assistiti). I record usano ancora il carico aggiunto.';

  @override
  String get lengthUnitsLabel => 'Misure corporee';

  @override
  String get workoutFullView => 'Vista completa';

  @override
  String routineRepeatTag(int n, int total) {
    return 'Blocco $n di $total';
  }

  @override
  String get routineAddAgain => 'Aggiungi di nuovo';

  @override
  String get routineAddAgainHint => 'Rifallo più avanti nell\'allenamento, con le sue serie';

  @override
  String get routineAddedAgain => 'Aggiunto di nuovo alla fine';

  @override
  String get routineAddedAgainHint => 'Trascinalo dove lo fai';

  @override
  String get restGlowSetting => 'Luce alla fine del recupero';

  @override
  String get restGlowHint =>
      'I bordi dello schermo si illuminano quando il recupero finisce, così te ne accorgi anche se non senti il bip';

  @override
  String bodyweightRatio(String x) {
    return 'Il tuo 1RM stimato è $x× il tuo peso corporeo';
  }

  @override
  String get healthAddReading => 'Aggiungi una misurazione';

  @override
  String get healthFromYours => 'Da Health Connect e dalle tue misurazioni · ultimi 30 giorni';

  @override
  String get reportKindSummary => 'Riepilogo';

  @override
  String get reportKindSummaryHint => 'Il periodo a colpo d\'occhio: totali, record e medie';

  @override
  String get reportKindTraining => 'Allenamento';

  @override
  String get reportKindTrainingHint => 'Per il tuo coach: ogni allenamento con serie, RPE e note';

  @override
  String get reportKindNutrition => 'Alimentazione';

  @override
  String get reportKindNutritionHint =>
      'Per il tuo nutrizionista: obiettivi, totali giornalieri e ogni pasto';

  @override
  String get reportKindFull => 'Tutto';

  @override
  String get reportKindFullHint => 'Allenamento, alimentazione, corpo e salute, giorno per giorno';

  @override
  String get reportKindFullNoFoodHint => 'Allenamento, corpo e salute, giorno per giorno';

  @override
  String get reportKickerTraining => 'REPORT DI ALLENAMENTO DETTAGLIATO';

  @override
  String get reportKickerNutrition => 'REPORT ALIMENTAZIONE';

  @override
  String get reportKickerFull => 'REPORT COMPLETO';

  @override
  String get reportWorkoutLog => 'Diario degli allenamenti';

  @override
  String get reportFoodLog => 'Diario alimentare';

  @override
  String get reportDayByDay => 'Giorno per giorno';

  @override
  String get reportGoalsLabel => 'Obiettivo giornaliero';

  @override
  String get reportGoalsRest => 'Obiettivo nei giorni di riposo';

  @override
  String get reportKcalOnTarget => 'Giorni entro il 10 % dell\'obiettivo calorico';

  @override
  String get reportProteinMet => 'Giorni con l\'obiettivo di proteine raggiunto';

  @override
  String get reportDailyTotals => 'Totali giornalieri';

  @override
  String get reportDateCol => 'DATA';

  @override
  String reportReadings(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n misurazioni',
      one: '1 misurazione',
    );
    return '$_temp0';
  }

  @override
  String get reportHealthAvg => 'Salute · media giornaliera';

  @override
  String get reportBodyHealth => 'Corpo e salute';

  @override
  String get reportCopyMarkdown => 'Copia come Markdown';

  @override
  String reportDetailCap(int n) {
    return 'I report dettagliati coprono fino a $n giorni, fino all\'ultimo giorno scelto.';
  }

  @override
  String get nutritionCopyDay => 'Copia la giornata';

  @override
  String get nutritionCopyFood => 'Solo cibo';

  @override
  String get nutritionCopyFoodHint => 'Pasti, alimenti, calorie e macro';

  @override
  String get nutritionCopyAll => 'Tutta la giornata';

  @override
  String get nutritionCopyAllHint => 'Anche allenamento, peso e dati di salute';

  @override
  String get routineGroupHint =>
      'Un gruppo è una cartella per ordinare le tue routine. Gli esercizi restano nella routine.';

  @override
  String get ramadanSuhoor => 'Suhoor';

  @override
  String get ramadanIftar => 'Iftar';

  @override
  String get ramadanMode => 'Modalità Ramadan';

  @override
  String get ramadanModeHint =>
      'Digiuna ogni giorno dal suhoor all\'iftar e tieni traccia dei digiuni completati e dei giorni da recuperare. Colazione e cena diventano suhoor e iftar.';

  @override
  String get ramadanTimesHint => 'Usa gli orari della tua città e aggiornali ogni pochi giorni.';

  @override
  String ramadanDay(int n) {
    return 'Ramadan · giorno $n';
  }

  @override
  String get ramadanUntilIftar => 'Fino all\'iftar';

  @override
  String get ramadanEatWindow => 'Puoi mangiare';

  @override
  String ramadanIftarAt(String time) {
    return 'Iftar alle $time';
  }

  @override
  String ramadanSuhoorUntil(String time) {
    return 'Suhoor fino alle $time';
  }

  @override
  String get ramadanSkippedToday => 'Oggi non hai digiunato';

  @override
  String get ramadanSkippedHint => 'Conta come un giorno da recuperare';

  @override
  String ramadanFasted(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n digiuni', one: '1 digiuno');
    return '$_temp0';
  }

  @override
  String ramadanOwed(int n) {
    return '$n da recuperare';
  }

  @override
  String get ramadanSkip => 'Non digiunare oggi';

  @override
  String get ramadanSkipUndo => 'Digiunare oggi';

  @override
  String get ramadanRestart => 'Inizia un nuovo Ramadan';

  @override
  String get ramadanRestartBody => 'Il conteggio dei digiuni e dei giorni da recuperare verrà azzerato.';

  @override
  String get trendFullView => 'Vista completa';

  @override
  String get trendTop => 'Serie più pesante';

  @override
  String get trendTopAssisted => 'Meno assistenza';

  @override
  String get trendReps => 'Più ripetizioni';

  @override
  String get trendVolume => 'Volume';

  @override
  String get trendTotalReps => 'Ripetizioni totali';

  @override
  String get trendSlope => 'Tendenza';

  @override
  String get trendFlat => 'Stabile';

  @override
  String trendUpMonth(String v) {
    return 'Circa $v in più al mese';
  }

  @override
  String trendDownMonth(String v) {
    return 'Circa $v in meno al mese';
  }

  @override
  String trendUpWeek(String v) {
    return 'Circa $v in più a settimana';
  }

  @override
  String trendDownWeek(String v) {
    return 'Circa $v in meno a settimana';
  }

  @override
  String get trendFlatLine => 'Stabile in questo periodo';

  @override
  String trendPerMonth(String v) {
    return '$v/mese';
  }

  @override
  String trendPerWeek(String v) {
    return '$v/sett.';
  }

  @override
  String get trendLineHint =>
      'La linea tratteggiata è la tua tendenza. Trascina sul grafico per vedere ogni giorno.';

  @override
  String get trendNeedMore => 'Registralo ancora qualche volta in questo periodo per vedere una tendenza.';

  @override
  String get muscleGoalsHint =>
      'Quante serie impegnative vuoi per ogni muscolo. Scegli un livello per tutti, poi regola i singoli muscoli.';

  @override
  String get muscleGoalsAll => 'Tutti i muscoli';

  @override
  String get muscleLevelKeep => 'Mantenimento';

  @override
  String get muscleLevelLight => 'Leggero';

  @override
  String get muscleLevelStandard => 'Standard';

  @override
  String get muscleLevelHigh => 'Alto';

  @override
  String get muscleLevelMax => 'Molto alto';

  @override
  String get muscleGoalsWeek => 'A settimana';

  @override
  String get muscleGoalsMonth => 'Al mese';

  @override
  String get muscleGoalOff => 'Non lo alleno';

  @override
  String get muscleGoalReset => 'Come tutti';

  @override
  String get muscleGoalsEdit => 'Obiettivi';

  @override
  String muscleOfGoal(String done, String goal) {
    return '$done di $goal';
  }

  @override
  String muscleGoalsMet(int n, int total) {
    return '$n muscoli su $total in obiettivo';
  }

  @override
  String get addMusclesWidget => 'Aggiungi il widget serie per muscolo';

  @override
  String get widgetHintMuscles => 'Le tue serie della settimana per ogni muscolo, in elenco';

  @override
  String get bodyShareSetting => 'Quota del peso corporeo';

  @override
  String get bodyShareHint =>
      'Quanta parte del tuo peso sposti. Flessioni circa 65 %, trazioni e squat 100 %.';

  @override
  String bodyShareCustom(int percent) {
    return 'Valore tuo · tocca per tornare a $percent %';
  }

  @override
  String get recoveryAdjust => 'Regola';

  @override
  String get recoverySpeedTitle => 'Il tuo recupero';

  @override
  String get recoverySpeedHint =>
      'Se la mappa dice che un muscolo è pronto ma è ancora indolenzito, scegli Lento.';

  @override
  String get recoverySpeedLabel => 'Quanto recuperi in fretta';

  @override
  String get recoverySpeedFast => 'Veloce';

  @override
  String get recoverySpeedNormal => 'Normale';

  @override
  String get recoverySpeedSlow => 'Lento';

  @override
  String get recoveryHowItWorks =>
      'Conta ogni serie con le sue ripetizioni, quanto era pesante per te (rispetto al tuo massimo in quell\'esercizio) e lo sforzo che registri: una serie a cedimento stanca più di una con 3 ripetizioni di riserva, e una sessione lunga richiede più tempo per smaltirsi.';

  @override
  String get trendChange => 'Variazione nel periodo';

  @override
  String get trendCount => 'Voci';

  @override
  String get trendLow => 'Minimo';

  @override
  String get dayTapHint => 'Tocca un esercizio o la durata per correggerli.';

  @override
  String get forgotEndTitle => 'Ti sei dimenticato di terminare?';

  @override
  String forgotEndBody(String time) {
    return 'La tua ultima serie è stata alle $time. Se ti sei fermato lì, termina l\'allenamento a quell\'ora così la durata è giusta.';
  }

  @override
  String forgotEndAction(String time) {
    return 'Termina alle $time';
  }

  @override
  String get suppProgressTitle => 'Serie di integratori';

  @override
  String get suppProgressAll => 'Tutti gli integratori';

  @override
  String get suppStreakNow => 'Serie attuale';

  @override
  String get suppStreakBest => 'Serie migliore';

  @override
  String get suppThisMonth => 'Questo mese';

  @override
  String suppDaysN(int n) {
    String _temp0 = intl.Intl.pluralLogic(n, locale: localeName, other: '$n giorni', one: '1 giorno');
    return '$_temp0';
  }

  @override
  String get suppLegendAll => 'Tutti assunti';

  @override
  String get suppLegendSome => 'Alcuni assunti';

  @override
  String get suppLegendNone => 'Nessuno assunto';

  @override
  String get suppEachOne => 'Per integratore, ultimi 30 giorni';

  @override
  String get suppSince => 'Lo assumi dal';

  @override
  String get suppTotalTakes => 'Numero di assunzioni';

  @override
  String get suppLast30 => 'Ultimi 30 giorni';

  @override
  String get suppNotDueYet => 'Nessuna assunzione prevista per ora';

  @override
  String get scanRow => 'Scansiona un codice a barre';

  @override
  String get scanRowHint => 'Con GymMane Scanner';

  @override
  String get scannerTitle => 'GymMane Scanner';

  @override
  String get scannerKicker => 'App della community · indipendente da Jesselicious';

  @override
  String get scannerBody => 'Scansiona un codice a barre e visualizza l\'alimento per controllarlo.';

  @override
  String get scannerBody2 =>
      'La ricerca dei prodotti avviene online, quindi è disponibile in un\'app separata.';

  @override
  String get scannerGet => 'Scarica GymMane Scanner';

  @override
  String get backupPreflightTitle => 'Controlla il backup prima di sostituire i dati';

  @override
  String get backupPreflightSubtitle =>
      'Non cambia nulla finché non confermi. Controlla i contenuti e gli avvisi qui sotto.';

  @override
  String get backupPreflightInvalidTitle => 'Impossibile importare il backup';

  @override
  String get backupPreflightInvalidSubtitle =>
      'L\'archivio è stato esaminato senza modificare i dati attuali.';

  @override
  String get backupPreflightSessions => 'Allenamenti';

  @override
  String get backupPreflightRoutines => 'Routine';

  @override
  String get backupPreflightNotes => 'Note';

  @override
  String get backupPreflightMedia => 'File multimediali associati';

  @override
  String get backupPreflightFiles => 'File';

  @override
  String get backupPreflightExpanded => 'Dimensione dopo l\'estrazione';

  @override
  String get backupPreflightUnknown => 'Sconosciuta';

  @override
  String get backupPreflightReplace => 'Sostituisci i dati attuali';

  @override
  String get aboutBasedOn => 'Basato su GymMane di InlitX';

  @override
  String get homeSlowDown => 'Oggi rallenta un po\'';

  @override
  String get moodWriteAboutIt => 'Write about it?';

  @override
  String get moodSavedJournalPrompt =>
      'Your mood is saved. Would you like to continue in your private journal?';

  @override
  String get openJournal => 'Apri il diario';

  @override
  String get moodCheckIn => 'Mood check-in';

  @override
  String get moodHowFeel => 'How do you feel?';

  @override
  String get moodRememberHint => 'Anything useful to remember?';

  @override
  String get moodTracking => 'Mood tracking';

  @override
  String get periodTracking => 'Period tracking';

  @override
  String get periodLogTitle => 'Period log';

  @override
  String get periodEstimateDisclaimer =>
      'Calendar estimates only. They are not contraception or medical advice.';

  @override
  String get periodMarkOngoing => 'Mark ongoing';

  @override
  String get periodAverageCycle => 'Average cycle';

  @override
  String get periodSymptoms => 'Symptoms';

  @override
  String get periodOptionalDetails => 'Optional details';

  @override
  String get periodAddEntry => 'Add a new entry';

  @override
  String get draftRoutine => 'Bozza della routine';

  @override
  String get routineNameRequired => 'Inserisci un nome per la routine.';

  @override
  String get routineUnavailableExercises => 'Rimuovi o sostituisci gli esercizi non disponibili.';

  @override
  String get weeklyDebriefEmpty => 'Registra prima un allenamento, poi controlla cosa è cambiato.';

  @override
  String get weeklyDebriefSignals => 'Segnali dalla settimana registrata';

  @override
  String get weeklyDebriefNoSignals =>
      'Questa settimana non ci sono segnali insoliti. Continua a usare il programma registrato come riferimento stabile.';

  @override
  String get weeklyDebriefDraft => 'Rivedi una bozza della routine';

  @override
  String get weeklyDebriefDraftDisclaimer =>
      'La bozza è solo un suggerimento. Nulla cambia finché non la esamini e la salvi.';

  @override
  String get foodPackageWarning => 'Controlla i valori sulla confezione prima di salvare.';

  @override
  String get coachingEvidenceTitle => 'Perché questo segnale?';

  @override
  String get coachingEvidenceSubtitle => 'Fonti verificate e limiti importanti';

  @override
  String get coachingEvidenceUnavailable =>
      'Al momento non è disponibile una fonte verificata per questo segnale.';

  @override
  String coachingEvidenceStrength(String strength) {
    return 'Solidità delle prove: $strength';
  }

  @override
  String get coachingEvidenceConsensus => 'Consenso';

  @override
  String get coachingEvidenceModerate => 'Moderata';

  @override
  String get coachingEvidenceLimited => 'Limitata';

  @override
  String get coachingEvidenceLimitations => 'LIMITI';

  @override
  String coachingEvidenceReviewed(String date) {
    return 'Verificata il $date';
  }

  @override
  String get coachingEvidenceOpen => 'Apri la fonte originale';

  @override
  String get groceryListTitle => 'Lista della spesa';

  @override
  String groceryListSubtitle(int plans, int left) {
    String _temp0 = intl.Intl.pluralLogic(
      plans,
      locale: localeName,
      other: '$plans piani in programma',
      one: '1 piano in programma',
    );
    String _temp1 = intl.Intl.pluralLogic(
      left,
      locale: localeName,
      other: 'rimangono $left articoli',
      one: 'rimane $left articolo',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String get groceryListEmpty =>
      'Assegna un piano alimentare ad almeno un giorno per creare una lista della spesa.';

  @override
  String groceryRawCooked(String raw, String cooked) {
    return '$raw crudo · $cooked cotto';
  }

  @override
  String groceryPortions(num portions) {
    return '$portions porzioni';
  }

  @override
  String get groceryClearChecked => 'Reimposta gli elementi selezionati';

  @override
  String get groceryOther => 'Altro';

  @override
  String readinessExerciseGap(int count, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tra $count esercizi, uno non viene registrato da $days giorni',
      one: '$count esercizio non viene registrato da $days giorni',
    );
    return '$_temp0';
  }

  @override
  String readinessLowSleep(String value) {
    return 'La media delle registrazioni recenti del sonno è $value.';
  }

  @override
  String readinessHealthSleep(String duration) {
    return 'Health Connect indica $duration di sonno recente, che potrebbe influire sull\'allenamento di oggi.';
  }

  @override
  String readinessLowEnergy(String value) {
    return 'La media delle registrazioni recenti dell\'energia è $value.';
  }

  @override
  String get readinessBeforeStartTitle => 'Controlla prima di iniziare';

  @override
  String get readinessBeforeStartHint =>
      'Un avvio prudente mantiene la routine, ma dimezza le serie di lavoro (arrotondando per eccesso) e riduce del 10% il peso esterno. Nulla cambia finché non lo scegli e la routine stessa resta invariata.';

  @override
  String get readinessStartPlanned => 'Inizia come previsto';

  @override
  String get readinessStartConservative => 'Inizia con cautela';

  @override
  String get periodOngoing => 'Ongoing';

  @override
  String get periodCalendarIntro => 'Choose a day to log your period and optional daily details.';

  @override
  String get periodLegendLogged => 'Logged period';

  @override
  String get periodLegendProjected => 'Projected period';

  @override
  String get periodLegendFertile => 'Estimated fertile window';

  @override
  String get periodLegendDetails => 'Day details logged';

  @override
  String get periodShowPeriodForecast => 'Show projected period';

  @override
  String get periodShowFertilityForecast => 'Show estimated fertile window';

  @override
  String get periodForecastNeedsHistory =>
      'No personal estimate yet. Log at least two cycle starts and two completed periods.';

  @override
  String get periodNextExpected => 'Estimated next period';

  @override
  String get periodEstimatedPhase => 'Estimated phase for this day';

  @override
  String get periodLearnPhases => 'Learn about phases';

  @override
  String get periodPhasesTitle => 'Cycle phases';

  @override
  String get periodPhasesIntro => 'A general guide only. Phase timing varies between people and cycles.';

  @override
  String get periodPhaseMenstrual => 'Menstrual phase';

  @override
  String get periodPhaseFollicular => 'Follicular phase';

  @override
  String get periodPhaseOvulatory => 'Ovulatory phase';

  @override
  String get periodPhaseLuteal => 'Luteal phase';

  @override
  String get periodPhaseMenstrualInfo => 'The uterine lining is shed during menstrual bleeding.';

  @override
  String get periodPhaseFollicularInfo => 'Follicles develop and the uterine lining may build again.';

  @override
  String get periodPhaseOvulatoryInfo =>
      'Ovulation may occur around this phase; a calendar estimate cannot confirm it.';

  @override
  String get periodPhaseLutealInfo => 'This phase follows ovulation; its length and symptoms can vary.';

  @override
  String get periodPhaseCaveat =>
      'These descriptions are educational, not a diagnosis or a way to determine fertility. Ask a qualified clinician about health concerns.';

  @override
  String get periodSelectedDay => 'Selected day';

  @override
  String get periodEndOnSelectedDay => 'Mark period ended on this day';

  @override
  String get periodStartOnSelectedDay => 'Mark period started on this day';

  @override
  String get periodAlreadyStarted => 'A period is already recorded as starting on this day.';

  @override
  String get periodAlreadyRecorded => 'This day is already within a recorded period.';

  @override
  String get periodDailyDetailsTitle => 'Daily details';

  @override
  String get periodFromHealthConnect => 'From Health Connect';

  @override
  String get periodFlow => 'Flow';

  @override
  String get periodFlowIntensity => 'Flow intensity';

  @override
  String get periodFlowSpotting => 'Spotting';

  @override
  String get periodFlowLight => 'Light';

  @override
  String get periodFlowMedium => 'Medium';

  @override
  String get periodFlowHeavy => 'Heavy';

  @override
  String get periodClots => 'Clots noticed';

  @override
  String get periodClotsNone => 'None';

  @override
  String get periodClotsSmall => 'Small';

  @override
  String get periodClotsMedium => 'Medium';

  @override
  String get periodClotsLarge => 'Large';

  @override
  String get periodPainLevel => 'Pain or cramps (0–10)';

  @override
  String get periodPainNone => 'No pain';

  @override
  String get periodPainSevere => 'Severe';

  @override
  String periodPainScaleValue(int value) {
    return '$value/10';
  }

  @override
  String get periodNone => 'none';

  @override
  String get periodAdditionalDetails => 'Additional details';

  @override
  String get periodCervicalMucus => 'Cervical mucus';

  @override
  String get periodMucusDry => 'Dry';

  @override
  String get periodMucusSticky => 'Sticky';

  @override
  String get periodMucusCreamy => 'Creamy';

  @override
  String get periodMucusWatery => 'Watery';

  @override
  String get periodMucusEggWhite => 'Egg-white-like';

  @override
  String get periodProduct => 'Period product';

  @override
  String get periodProductPad => 'Pad';

  @override
  String get periodProductTampon => 'Tampon';

  @override
  String get periodProductCup => 'Cup';

  @override
  String get periodProductDisc => 'Disc';

  @override
  String get periodProductOther => 'Other';

  @override
  String get periodCheckProduct => 'Check product';

  @override
  String get periodProductEventTime => 'When did this product action happen?';

  @override
  String get periodChangeProduct => 'Changed / emptied';

  @override
  String get periodProductChecked => 'Checked';

  @override
  String get periodProductChanged => 'Changed or emptied';

  @override
  String get periodPrivateNotes => 'Notes';

  @override
  String get periodHealthConnectHint =>
      'If enabled, supported flow and cervical mucus records can sync to Health Connect. Notes and other details stay in Jesselicious.';

  @override
  String get periodOptional => 'Optional';

  @override
  String get periodNotRecorded => 'Not recorded';

  @override
  String get periodTrainingReadiness => 'Training readiness (self-rated)';

  @override
  String get periodDaySaved => 'Daily details saved.';

  @override
  String get periodCycleDetails => 'Cycle details';

  @override
  String get periodCycleNotes => 'Cycle notes';

  @override
  String get periodCycleLength => 'Cycle length';

  @override
  String periodDays(int days) {
    return '$days days';
  }

  @override
  String get periodCycleRecord => 'Period record';

  @override
  String get periodStarted => 'Started';

  @override
  String get periodEnded => 'Ended';

  @override
  String get periodEditCycle => 'Edit cycle details';

  @override
  String get periodSymptomCramps => 'Cramps';

  @override
  String get periodSymptomBloating => 'Bloating';

  @override
  String get periodSymptomHeadache => 'Headache';

  @override
  String get periodSymptomFatigue => 'Fatigue';

  @override
  String get periodSymptomLowMood => 'Low mood';

  @override
  String get periodSymptomNausea => 'Nausea';

  @override
  String get periodSymptomBackPain => 'Back pain';

  @override
  String get periodSymptomBreastTenderness => 'Breast tenderness';

  @override
  String get periodSymptomDiarrhea => 'Diarrhea';

  @override
  String get periodSymptomCravings => 'Cravings';

  @override
  String get periodSymptomInsomnia => 'Sleep difficulty';

  @override
  String get periodSymptomDizziness => 'Dizziness';

  @override
  String get periodDailyWellbeing => 'Daily wellbeing';

  @override
  String get periodInsightsTitle => 'Cycle insights';

  @override
  String get periodInsightsSubtitle => 'Daily ratings and workout-session check-ins are shown separately.';

  @override
  String get periodInsightsDailyTitle => 'Daily ratings · unique days';

  @override
  String get periodInsightsWorkoutTitle => 'Workout-session ratings';

  @override
  String get periodInsightsNoData => 'No logged ratings or workout sessions have an estimated phase yet.';

  @override
  String get periodInsightsNoPhaseData => 'No recorded data';

  @override
  String periodInsightsMetric(String metric, String value, int count) {
    return '$metric: $value/5 · n=$count';
  }

  @override
  String periodInsightsSessions(int count) {
    return 'Workout sessions: $count';
  }

  @override
  String periodInsightsAverageDuration(String value, int count) {
    return 'Average session length: $value min (n=$count)';
  }

  @override
  String get periodInsightsSmallSample => 'Small sample — interpret cautiously';

  @override
  String get periodInsightsDisclaimer =>
      'Cycle phases and cycle days are estimates. Patterns are associations, not causes; daily ratings count logged dates, and workout check-ins count sessions.';

  @override
  String periodInsightsUnassigned(int days, int sessions) {
    return 'Not included in phase summaries: $days daily-rating days and $sessions workout sessions without an estimated phase.';
  }

  @override
  String periodInsightsPhaseHeader(String phase) {
    return 'Estimated phase: $phase';
  }

  @override
  String get periodProductProfile => 'Product profile';

  @override
  String get periodProductAddProfile => 'Add profile';

  @override
  String get periodProductEditProfile => 'Edit profile';

  @override
  String get periodProductDeleteProfile => 'Delete profile';

  @override
  String periodProductDeleteProfileBody(String name) {
    return 'Remove “$name”? Logged events keep their saved product details.';
  }

  @override
  String get periodProductProfileName => 'Profile name';

  @override
  String get periodProductProfileNameHint => 'e.g., Everyday cup';

  @override
  String get periodProductCapacity => 'Capacity (mL)';

  @override
  String get periodProductCapacityHint => 'Enter the stated capacity';

  @override
  String get periodProductCapacityInvalid => 'Enter a whole number above 0.';

  @override
  String get periodProductAbsorbency => 'Absorbency';

  @override
  String get periodProductAbsorbencyLight => 'Light';

  @override
  String get periodProductAbsorbencyRegular => 'Regular';

  @override
  String get periodProductAbsorbencyMaxi => 'Maxi';

  @override
  String get periodProductAbsorbencySuperPlus => 'Super Plus';

  @override
  String get periodProductRecordFullness => 'Record fullness / saturation';

  @override
  String get periodProductMeasurementHint => 'Optional rough observation, not a safety measure.';

  @override
  String periodProductFullness(int percent) {
    return 'Observed fullness / saturation: $percent%';
  }

  @override
  String get periodStopProduct => 'Stop use (no new product)';

  @override
  String get periodProductStopped => 'Stopped using';

  @override
  String get periodProductCancel => 'Cancel';

  @override
  String get periodProductTimerTitle => 'Product check estimate';

  @override
  String get periodProductTimerNone => 'No active product interval';

  @override
  String get periodProductTimerActive => 'Estimated check time';

  @override
  String get periodProductTimerOverdue => 'Estimated check time has passed';

  @override
  String get periodProductTimerStopped => 'Product use stopped';

  @override
  String get periodProductTimerNeedsReadings => 'Not enough readings for an estimate';

  @override
  String periodProductTimerDueAt(String date, String time) {
    return 'Estimated check: $date at $time';
  }

  @override
  String get periodProductTimerMeasured => 'Estimated from your saved readings';

  @override
  String get periodProductTimerFallback => 'Using your manual interval';

  @override
  String get periodProductTimerCaveat =>
      'This is only an estimate, not a safety guarantee. Check or change products based on your needs.';

  @override
  String get periodProductReminderEnabled => 'Product check reminders';

  @override
  String get periodProductReminderDescription =>
      'Optional reminder before the estimated time, with one bounded follow-up.';

  @override
  String get periodProductReminderLeadTime => 'Remind me before the estimate';

  @override
  String get periodProductManualInterval => 'Manual fallback interval';

  @override
  String get periodProductManualIntervalUnset => 'Not set';

  @override
  String get periodProductManualIntervalHint =>
      'Used only when there are not enough measured readings to estimate a time.';

  @override
  String get periodProductReminderLeadTitle => 'Product check reminder';

  @override
  String get periodProductReminderLeadBody => 'Your estimated product check time is approaching.';

  @override
  String get periodProductReminderOverdueTitle => 'Product check follow-up';

  @override
  String get periodProductReminderOverdueBody =>
      'Your estimated product check time has passed. Check based on your needs.';

  @override
  String periodProductHours(int hours) {
    String _temp0 = intl.Intl.pluralLogic(hours, locale: localeName, other: '$hours hours', one: '1 hour');
    return '$_temp0';
  }

  @override
  String periodProductMinutes(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes minutes',
      one: '1 minute',
    );
    return '$_temp0';
  }

  @override
  String get periodInsightsByPhase => 'By phase';

  @override
  String get periodInsightsByCycleDay => 'By cycle day';

  @override
  String get periodInsightsDuration => 'Session length';

  @override
  String get periodInsightsNoCycleDays => 'No cycle-day estimates yet.';

  @override
  String get periodInsightsNoMetric => 'No observations for this measure yet.';

  @override
  String periodInsightsPhasePoint(String phase, String value, int count) {
    return 'Estimated $phase: $value from $count observations';
  }

  @override
  String periodInsightsPhasePointEmpty(String phase) {
    return 'No observations for estimated $phase';
  }

  @override
  String periodInsightsCycleDayLabel(int day) {
    return 'Day $day';
  }

  @override
  String periodInsightsCycleDayPoint(int day, String value, int count) {
    return 'Cycle day $day: $value from $count observations';
  }

  @override
  String periodInsightsCount(int count) {
    return 'n=$count';
  }

  @override
  String periodInsightsObservationCount(int count) {
    return 'Observations: $count';
  }

  @override
  String periodInsightsUnassignedCycleDay(int days, int sessions) {
    return 'Not included in the cycle-day chart: $days daily-rating days and $sessions workout sessions without a cycle-day estimate.';
  }

  @override
  String get periodProductInsightsTitle => 'Product-use observations';

  @override
  String get periodProductTrainingChanges => 'Product changes';

  @override
  String get periodProductTrainingFullness => 'Average fullness at change';

  @override
  String periodProductTrainingEvidenceConclusion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count product events can help show individual timing, leakage-management needs, and bleeding-burden patterns alongside training.',
      one:
          'One product event can provide an initial training-context signal; repeated days are more informative.',
      zero: 'No product events are aligned with a training day in this view yet.',
    );
    return '$_temp0 Product change frequency and fullness are not blood-volume measurements and do not diagnose a condition; frequent or disruptive bleeding is worth discussing with a qualified healthcare professional.';
  }

  @override
  String periodProductInsightsEventCount(int count) {
    return 'Events: $count';
  }

  @override
  String get periodProductInsightsFullnessAtChange => 'Recorded fullness at change (%)';

  @override
  String periodProductInsightsMissingChanges(int count) {
    return 'Changes without a fullness reading: $count';
  }

  @override
  String periodProductInsightsUnassignedPhase(int count) {
    return 'Not included in phase groups: $count product events without an estimated phase.';
  }

  @override
  String periodProductInsightsUnassignedCycleDay(int count) {
    return 'Not included in cycle-day groups: $count product events without an estimated cycle day.';
  }

  @override
  String get periodProductInsightsDisclaimer =>
      'Fullness entries are descriptive observations only; they do not represent blood volume or a product safety threshold.';

  @override
  String get periodProductInsightsMpUnavailable =>
      'No Menstrual Pictogram result is shown; the instrument’s exact requirements and permission for use in this app have not been confirmed.';

  @override
  String get periodCycleComparisonTitle => 'Cycle-to-cycle comparison';

  @override
  String periodCycleComparisonStart(String date) {
    return 'Cycle starting $date';
  }

  @override
  String periodCycleComparisonLoggedDays(int count) {
    return 'Days with pain or flow logged: $count';
  }

  @override
  String get periodTrackingOnboardingHint =>
      'Conserva le date e i sintomi del ciclo su questo dispositivo, pronti per dare contesto agli allenamenti futuri.';

  @override
  String get periodSettingsNoHistory => 'Nessun ciclo registrato.';

  @override
  String get periodSettingsHistoryLocal => 'La cronologia del ciclo ? disponibile in locale.';

  @override
  String get periodCycleInProgress => 'Ciclo attuale in corso';

  @override
  String get periodMonths6 => '6M';

  @override
  String get periodComparisonNormalizedHint =>
      'Ogni linea usa la propria scala per confrontare le tendenze, non le unità grezze. I pattern mostrano associazioni, non cause.';

  @override
  String periodCorrelationEvidenceConclusion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count giorni di questo intervallo contengono entrambi i segnali selezionati. Una ripetizione su più cicli è più informativa di un solo punto.',
      one:
          'Un giorno di questo intervallo contiene entrambi i segnali selezionati. Una ripetizione su più cicli è più informativa di un solo punto.',
      zero:
          'In questo intervallo non c’è ancora alcun giorno con entrambi i segnali selezionati. Continua a registrarli.',
    );
    return '$_temp0 Questo mostra associazioni, non cause; un pattern ricorrente e limitante va discusso con un professionista sanitario qualificato.';
  }

  @override
  String get periodHealthSummaryTitle => 'Riepilogo salute del ciclo';

  @override
  String get periodHealthCyclesLogged => 'Cicli registrati';

  @override
  String get periodHealthDailyEntries => 'Voci giornaliere';

  @override
  String periodHealthEvidenceConclusion(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count voci giornaliere possono mostrare tempi e ricorrenze tra cicli.',
      one: 'Una voce giornaliera avvia uno storico personale, ma per interpretare i tempi servono più cicli.',
      zero: 'Non ci sono ancora voci giornaliere. Le note prospettiche possono mostrare tempi e ricorrenze.',
    );
    return '$_temp0 Questo riepilogo può aiutare un confronto clinico, ma non è una diagnosi.';
  }

  @override
  String get periodTrackingPrivacyTitle => 'A note about period data';

  @override
  String get periodTrackingPrivacyBody =>
      'In some jurisdictions, menstrual-cycle data has been sought or used in legal proceedings, including prosecutions related to pregnancy outcomes. Consider the laws where you live and who can access your device before recording it.';

  @override
  String get periodHealthConnectWriteWarningTitle => 'Before enabling Health Connect writes';

  @override
  String get periodHealthConnectWriteWarningBody =>
      'If you continue, Jesselicious will request permission to write period entries and daily logs to Health Connect. It may also add existing local period records. Apps you authorize in Health Connect may be able to access this data.';

  @override
  String get healthLinkReadPeriods => 'Read period records';

  @override
  String get healthLinkReadPeriodsHint => 'Import periods recorded by your other health apps.';

  @override
  String get healthLinkWritePeriods => 'Share periods with Health Connect';

  @override
  String get healthLinkWritePeriodsHint => 'Send completed periods you log here to Health Connect.';

  @override
  String get periodExportFilename => 'jesselicious-period-history.json';

  @override
  String get periodExportSubject => 'Jesselicious period history';

  @override
  String get periodExportTitle => 'Export local period history';

  @override
  String get periodExportHint =>
      'JSON export of local period records only; excludes workouts and Health Connect imports.';

  @override
  String get periodDeleteLocalTitle => 'Delete local period data';

  @override
  String get periodDeleteLocalHint =>
      'Removes local entries, daily logs, profiles, and events; imported Health Connect records remain.';

  @override
  String get periodDeleteLocalBody =>
      'Delete all locally recorded period history and product profiles from Jesselicious? This cannot be undone. Imported Health Connect records and Health Connect permissions are managed separately.';

  @override
  String get seasonalDecorationsSetting => 'Decorazioni stagionali';

  @override
  String get backupContinuousSync => 'Mantieni sincronizzati i dispositivi';

  @override
  String get backupContinuousSyncHint =>
      'Salva le modifiche e controlla la cartella ogni pochi minuti mentre l’app è aperta.';

  @override
  String activityGuidance(String level, String factor) {
    String _temp0 = intl.Intl.selectLogic(level, {
      'sedentary': 'Lavoro sedentario e poco o nessun allenamento',
      'light': 'Allenamento 1–2 giorni a settimana',
      'moderate': 'Allenamento 3–5 giorni a settimana',
      'other': 'Allenamento 6–7 giorni a settimana o lavoro fisico',
    });
    return '$_temp0 · ×$factor';
  }

  @override
  String activityWorkoutSuggestion(String level) {
    return 'Usa $level, suggerito dai tuoi allenamenti';
  }

  @override
  String get exerciseFilterPinHint => 'Tieni premuto un filtro per fissarlo o rimuoverlo.';

  @override
  String get exerciseFilterPin => 'Fissa filtro';

  @override
  String get exerciseFilterUnpin => 'Rimuovi filtro fissato';

  @override
  String get librePodsHrmSetting => 'Frequenza cardiaca AirPods con LibrePods';

  @override
  String get librePodsHrmHint => 'Richiede LibrePods e l’accesso alla frequenza cardiaca in Health Connect.';

  @override
  String get librePodsHrmMissing => 'Installa LibrePods per misurare la frequenza cardiaca con gli AirPods.';

  @override
  String get hrStrapSetting => 'Cardiofrequenzimetro';

  @override
  String get hrStrapHint => 'Una fascia o un orologio che trasmette la frequenza cardiaca via Bluetooth';

  @override
  String get hrStrapConnect => 'Connetti';

  @override
  String get hrStrapForgetTitle => 'Dimenticare questo cardiofrequenzimetro?';

  @override
  String get hrStrapForgetBody => 'Jesselicious non leggerà più questo dispositivo durante gli allenamenti.';

  @override
  String get hrStrapForget => 'Dimentica';

  @override
  String get close => 'Chiudi';

  @override
  String get birthDate => 'Data di nascita';

  @override
  String get holdToFinish => 'Tieni premuto per terminare';

  @override
  String get tplCalisPush => 'Passa dalle ripetizioni negative ai piegamenti rigorosi su un braccio.';

  @override
  String get tplCalisPull =>
      'Sviluppa presa e forza di trazione passo dopo passo fino alle trazioni alla sbarra.';

  @override
  String get tplCalisSquat => 'Sviluppa mobilità, equilibrio e forza per eseguire lo squat su una gamba.';

  @override
  String get awardWorkouts500Name => 'Five hundred';

  @override
  String get awardWorkouts500Line => 'Five hundred workouts logged.';

  @override
  String get awardWinterName => 'Guerriero d’inverno';

  @override
  String get awardWinterLine => 'Allenati cinque volte durante la stagione invernale.';

  @override
  String get stickerAnimated => 'Video animato';

  @override
  String get stickerMakingVideo => 'Creazione del video…';

  @override
  String get stickerVideoSaved => 'Video salvato nella galleria';

  @override
  String get stickerStory => 'Storia Instagram';

  @override
  String get useRuler => 'Usa il righello';

  @override
  String get streakByGoalSetting => 'Serie in base all’obiettivo settimanale';

  @override
  String get saveChangesPickBody => 'Scegli quali modifiche salvare nella routine.';

  @override
  String get arrangeTitle => 'Organizza la routine';

  @override
  String get arrangeAction => 'Organizza';

  @override
  String get arrangeSpread => 'Distribuisci i gruppi muscolari';

  @override
  String get arrangeSpreadHint => 'Allontana gli esercizi che allenano gli stessi muscoli.';

  @override
  String get arrangeSpreadDone => 'Esercizi riordinati per gruppo muscolare';

  @override
  String get arrangePair => 'Abbina come superserie';

  @override
  String get arrangePairHint => 'Abbina esercizi vicini che allenano muscoli diversi.';

  @override
  String arrangePairDone(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Create $n superserie',
      one: 'Creata $n superserie',
    );
    return '$_temp0';
  }

  @override
  String get arrangeNothing => 'Niente da migliorare';

  @override
  String get saveToMyFoods => 'Salva nei miei alimenti';

  @override
  String get progSchemeStraight => 'Serie lineari';

  @override
  String get progSchemeTop => 'Serie principale';

  @override
  String get progSchemePyramid => 'Piramidale';

  @override
  String get progEffortHold => 'Limite di sforzo raggiunto: mantieni questo peso.';

  @override
  String nextTough(String cap) {
    return 'Oltre il limite di sforzo $cap: ripeti questo carico.';
  }

  @override
  String nextWave(int n) {
    return 'Settimana $n del 5/3/1: termina con quante più ripetizioni corrette possibile.';
  }

  @override
  String get nextWaveLight =>
      'Settimana leggera: mantieni le serie facili con un massimale di allenamento ridotto.';

  @override
  String get momentAddNote => 'Aggiungi una nota';

  @override
  String get momentNoteTitle => 'Nota sulla foto';

  @override
  String get momentNoteHint => 'Pump, illuminazione, ora del giorno…';

  @override
  String get repHold => 'Pausa dopo ogni ripetizione';

  @override
  String get repHoldHint => 'Aggiungi una breve pausa dopo ogni ripetizione con carico';

  @override
  String get repHoldOn => 'Dopo ogni ripetizione segue una breve pausa';

  @override
  String repOfN(int n, int total) {
    return 'Ripetizione $n di $total';
  }

  @override
  String startRepHold(int seconds, int reps) {
    return 'Mantieni la posizione per $seconds s in ciascuna delle $reps ripetizioni';
  }

  @override
  String get helpStreakQ => 'Perché la mia serie si è interrotta?';

  @override
  String helpStreakA(String section, String row) {
    return 'Con un piano settimanale, un giorno programmato senza allenamento interrompe la serie. Tieni premuto il giorno in Home per contrassegnarlo come giorno di riposo, oppure attiva Impostazioni › $section › $row per conteggiare solo l’obiettivo settimanale.';
  }

  @override
  String get notifRecoveryGoal => 'Obiettivo di recupero raggiunto';

  @override
  String notifRecoveryPhaseNow(String ended, String next) {
    return '$ended completato · inizia $next';
  }

  @override
  String get hcSection => 'Health Connect';

  @override
  String get hcFoodWrite => 'Condividi i pasti con Health Connect';

  @override
  String get hcFoodWriteHint => 'Esporta calorie, macronutrienti e nutrienti dei pasti.';

  @override
  String get healthLinkWorkouts => 'Importa gli allenamenti da Health Connect';

  @override
  String get healthLinkWorkoutsHint => 'Aggiungi alla cronologia gli allenamenti registrati in altre app.';

  @override
  String get bpAvgPulse => 'Polso medio';

  @override
  String get bpCrisis => 'Crisi ipertensiva';

  @override
  String get bpDeleteTitle => 'Eliminare questa misurazione della pressione?';

  @override
  String get bpElevated => 'Elevata';

  @override
  String get bpEmpty => 'Aggiungi una misurazione della pressione per vedere i livelli e lo storico.';

  @override
  String get bpGuide =>
      'Le categorie seguono le linee guida AHA; questo strumento non sostituisce il parere medico.';

  @override
  String get bpInNormal => 'Nell’intervallo normale';

  @override
  String get bpNormal => 'Normale';

  @override
  String bpReadings(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n misurazioni',
      one: '1 misurazione',
      zero: 'Nessuna misurazione',
    );
    return '$_temp0';
  }

  @override
  String bpShare(int normal, int total) {
    return '$normal misurazioni su $total rientrano nell’intervallo normale.';
  }

  @override
  String get bpStage1 => 'Pressione alta · Stadio 1';

  @override
  String get bpStage2 => 'Pressione alta · Stadio 2';

  @override
  String get suppOrderTitle => 'Ordina gli integratori';

  @override
  String get suppOrderHint => 'Trascinali nell’ordine in cui li assumi.';

  @override
  String get suppOrderByTime => 'Ordina per orario';

  @override
  String suppHistoryTitle(String date) {
    return 'Assunto ogni giorno dal $date?';
  }

  @override
  String suppHistoryBody(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          'I $count giorni previsti vengono segnati come assunti, così le statistiche iniziano dalla tua cronologia.',
      one:
          'L’unico giorno previsto viene segnato come assunto, così le statistiche iniziano dalla tua cronologia.',
    );
    return '$_temp0 In seguito puoi deselezionare qualsiasi giorno.';
  }

  @override
  String get suppHistoryYes => 'Segna come assunti';

  @override
  String get suppHistoryNo => 'Inizia senza dati';

  @override
  String suppHistoryDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count giorni selezionati',
      one: '1 giorno selezionato',
    );
    return '$_temp0';
  }

  @override
  String get shareInstagramStory => 'Condividi nella tua storia di Instagram';

  @override
  String get voicePointStart =>
      'Quando inizi, ti indica la prima serie. Se non fai una pausa, ti indica subito la successiva.';

  @override
  String get wearHeartLive => 'Frequenza cardiaca durante gli allenamenti';

  @override
  String get weightDeleteTitle => 'Eliminare questa pesata?';

  @override
  String get widgetGlassHint =>
      'Mostra lo sfondo dietro ai widget. Sui dispositivi Samsung con One UI 7 o versioni successive, lo sfondo appare sfocato.';

  @override
  String get widgetGlassSetting => 'Sfondo trasparente';

  @override
  String get widgetOpacity => 'Opacità';

  @override
  String get widgetNutritionOffHome => 'Attiva Nutrizione in Impostazioni › Home per usare questo widget.';

  @override
  String get detailTargetPectoralisMajor => 'Grande pettorale';

  @override
  String get detailTargetPectoralisMajorClavicular => 'Porzione clavicolare del grande pettorale';

  @override
  String get detailTargetPectoralisMajorSternocostal => 'Porzione sternocostale del grande pettorale';

  @override
  String get detailTargetPectoralisMajorAbdominal => 'Porzione addominale del grande pettorale';

  @override
  String get detailTargetPectoralisMinor => 'Piccolo pettorale';

  @override
  String get detailTargetDeltoidAnterior => 'Deltoide anteriore';

  @override
  String get detailTargetDeltoidLateral => 'Deltoide laterale';

  @override
  String get detailTargetDeltoidPosterior => 'Deltoide posteriore';

  @override
  String get detailTargetTrapeziusUpper => 'Trapezio superiore';

  @override
  String get detailTargetTrapeziusMiddle => 'Trapezio medio';

  @override
  String get detailTargetTrapeziusLower => 'Trapezio inferiore';

  @override
  String get detailTargetSerratusAnterior => 'Dentato anteriore';

  @override
  String get detailTargetRhomboids => 'Romboidi';

  @override
  String get detailTargetRhomboidMajor => 'Grande romboide';

  @override
  String get detailTargetRhomboidMinor => 'Piccolo romboide';

  @override
  String get detailTargetLevatorScapulae => 'Elevatore della scapola';

  @override
  String get detailTargetLatissimusDorsi => 'Gran dorsale';

  @override
  String get detailTargetTeresMajor => 'Grande rotondo';

  @override
  String get detailTargetSupraspinatus => 'Sovraspinato';

  @override
  String get detailTargetInfraspinatus => 'Infraspinato';

  @override
  String get detailTargetTeresMinor => 'Piccolo rotondo';

  @override
  String get detailTargetSubscapularis => 'Sottoscapolare';

  @override
  String get detailTargetBicepsBrachii => 'Bicipite brachiale';

  @override
  String get detailTargetBicepsBrachiiLong => 'Capo lungo del bicipite brachiale';

  @override
  String get detailTargetBicepsBrachiiShort => 'Capo breve del bicipite brachiale';

  @override
  String get detailTargetBrachialis => 'Brachiale';

  @override
  String get detailTargetBrachioradialis => 'Brachioradiale';

  @override
  String get detailTargetTricepsBrachii => 'Tricipite brachiale';

  @override
  String get detailTargetTricepsBrachiiLong => 'Capo lungo del tricipite brachiale';

  @override
  String get detailTargetTricepsBrachiiLateral => 'Capo laterale del tricipite brachiale';

  @override
  String get detailTargetTricepsBrachiiMedial => 'Capo mediale del tricipite brachiale';

  @override
  String get detailTargetAnconeus => 'Anconeo';

  @override
  String get detailTargetForearmPronators => 'Pronatori dell’avambraccio';

  @override
  String get detailTargetPronatorTeres => 'Pronatore rotondo';

  @override
  String get detailTargetPronatorQuadratus => 'Pronatore quadrato';

  @override
  String get detailTargetForearmSupinators => 'Supinatori dell’avambraccio';

  @override
  String get detailTargetSupinator => 'Supinator';

  @override
  String get detailTargetWristFlexors => 'Wrist flexors';

  @override
  String get detailTargetFlexorCarpiRadialis => 'Flexor carpi radialis';

  @override
  String get detailTargetFlexorCarpiUlnaris => 'Flexor carpi ulnaris';

  @override
  String get detailTargetPalmarisLongus => 'Palmaris longus';

  @override
  String get detailTargetWristExtensors => 'Wrist extensors';

  @override
  String get detailTargetExtensorCarpiRadialisLongus => 'Extensor carpi radialis longus';

  @override
  String get detailTargetExtensorCarpiRadialisBrevis => 'Extensor carpi radialis brevis';

  @override
  String get detailTargetExtensorCarpiUlnaris => 'Extensor carpi ulnaris';

  @override
  String get detailTargetExtrinsicFingerFlexors => 'Extrinsic finger flexors';

  @override
  String get detailTargetFlexorDigitorumSuperficialis => 'Flexor digitorum superficialis';

  @override
  String get detailTargetFlexorDigitorumProfundus => 'Flexor digitorum profundus';

  @override
  String get detailTargetFlexorPollicisLongus => 'Flexor pollicis longus';

  @override
  String get detailTargetExtrinsicFingerExtensors => 'Extrinsic finger extensors';

  @override
  String get detailTargetExtensorDigitorum => 'Extensor digitorum';

  @override
  String get detailTargetExtensorIndicis => 'Extensor indicis';

  @override
  String get detailTargetExtensorDigitiMinimi => 'Extensor digiti minimi';

  @override
  String get detailTargetExtensorPollicisLongus => 'Extensor pollicis longus';

  @override
  String get detailTargetExtensorPollicisBrevis => 'Extensor pollicis brevis';

  @override
  String get detailTargetThenarMuscles => 'Thenar muscles';

  @override
  String get detailTargetHypothenarMuscles => 'Hypothenar muscles';

  @override
  String get detailTargetHandInterossei => 'Hand interossei';

  @override
  String get detailTargetHandLumbricals => 'Hand lumbricals';

  @override
  String get detailTargetAdductorPollicis => 'Adductor pollicis';

  @override
  String get detailTargetRectusAbdominis => 'Rectus abdominis';

  @override
  String get detailTargetAbdominalObliques => 'Abdominal obliques';

  @override
  String get detailTargetExternalOblique => 'External oblique';

  @override
  String get detailTargetInternalOblique => 'Internal oblique';

  @override
  String get detailTargetTransversusAbdominis => 'Transversus abdominis';

  @override
  String get detailTargetErectorSpinae => 'Erector spinae';

  @override
  String get detailTargetIliocostalis => 'Iliocostalis (erector spinae column)';

  @override
  String get detailTargetLongissimus => 'Longissimus (erector spinae column)';

  @override
  String get detailTargetSpinalis => 'Spinalis (erector spinae column)';

  @override
  String get detailTargetLumbarMultifidus => 'Lumbar multifidus';

  @override
  String get detailTargetSemispinalisThoracis => 'Semispinalis thoracis';

  @override
  String get detailTargetQuadratusLumborum => 'Quadratus lumborum';

  @override
  String get detailTargetQuadriceps => 'Quadriceps';

  @override
  String get detailTargetVasti => 'Vasti';

  @override
  String get detailTargetRectusFemoris => 'Rectus femoris';

  @override
  String get detailTargetVastusLateralis => 'Vastus lateralis';

  @override
  String get detailTargetVastusMedialis => 'Vastus medialis';

  @override
  String get detailTargetVastusIntermedius => 'Vastus intermedius';

  @override
  String get detailTargetHipExtendingHamstrings => 'Hip-extending hamstrings';

  @override
  String get detailTargetKneeFlexingHamstrings => 'Knee-flexing hamstrings';

  @override
  String get detailTargetBicepsFemorisLong => 'Biceps femoris (long head)';

  @override
  String get detailTargetBicepsFemorisShort => 'Biceps femoris (short head)';

  @override
  String get detailTargetSemitendinosus => 'Semitendinosus';

  @override
  String get detailTargetSemimembranosus => 'Semimembranosus';

  @override
  String get detailTargetGluteusMaximus => 'Gluteus maximus';

  @override
  String get detailTargetGluteusMedius => 'Gluteus medius';

  @override
  String get detailTargetGluteusMinimus => 'Gluteus minimus';

  @override
  String get detailTargetGlutealAbductors => 'Gluteal abductors';

  @override
  String get detailTargetTricepsSurae => 'Triceps surae';

  @override
  String get detailTargetGastrocnemiusMedial => 'Gastrocnemius (medial head)';

  @override
  String get detailTargetGastrocnemiusLateral => 'Gastrocnemius (lateral head)';

  @override
  String get detailTargetSoleus => 'Soleus';

  @override
  String get detailRegionChest => 'Chest';

  @override
  String get detailRegionShoulders => 'Shoulders and upper back';

  @override
  String get detailRegionArms => 'Arms and hands';

  @override
  String get detailRegionTrunk => 'Trunk and spine';

  @override
  String get detailRegionLegs => 'Glutes and legs';

  @override
  String get detailTargets => 'Muscles in detail';

  @override
  String get detailSets => 'Muscles in detail';

  @override
  String get detailEmptySelection => 'None yet';

  @override
  String get detailSearchTargets => 'Search muscles';

  @override
  String get detailClear => 'Clear all';

  @override
  String get detailReset => 'Restore default';

  @override
  String get detailCreate => 'Your own label';

  @override
  String get detailLabelName => 'New label';

  @override
  String get detailDuplicateLabel => 'That name is already in use';

  @override
  String get detailUnavailable => 'Removed label';

  @override
  String get detailExplain => 'A set counts for every muscle it works.';

  @override
  String get detailAnatomy => 'Muscles';

  @override
  String get detailGroups => 'Groups';

  @override
  String get detailCustom => 'Your labels';

  @override
  String get detailNoSets => 'No sets in this period yet';

  @override
  String get detailNoAssigned => 'Edit your exercises to sort these sets';

  @override
  String get detailShowZero => 'Show untrained ones';

  @override
  String get detailZero => 'No sets';

  @override
  String get detailTargetNeckFlexors => 'Neck flexors';

  @override
  String get detailTargetNeckExtensors => 'Neck extensors';

  @override
  String get detailTargetNeckLateralFlexors => 'Neck lateral flexors';

  @override
  String get detailTargetSternocleidomastoid => 'Sternocleidomastoid';

  @override
  String get detailTargetScaleneAnterior => 'Anterior scalene';

  @override
  String get detailTargetScaleneMiddle => 'Middle scalene';

  @override
  String get detailTargetScalenePosterior => 'Posterior scalene';

  @override
  String get detailTargetLongusColli => 'Longus colli';

  @override
  String get detailTargetLongusCapitis => 'Longus capitis';

  @override
  String get detailTargetSpleniusCapitis => 'Splenius capitis';

  @override
  String get detailTargetSpleniusCervicis => 'Splenius cervicis';

  @override
  String get detailTargetSemispinalisCapitis => 'Semispinalis capitis';

  @override
  String get detailTargetSemispinalisCervicis => 'Semispinalis cervicis';

  @override
  String get detailTargetCervicalMultifidus => 'Cervical multifidus';

  @override
  String get detailTargetHipAdductors => 'Hip adductors';

  @override
  String get detailTargetAdductorMagnus => 'Adductor magnus';

  @override
  String get detailTargetAdductorMagnusAdductor => 'Adductor magnus (adductor part)';

  @override
  String get detailTargetAdductorMagnusIschiocondylar => 'Adductor magnus (ischiocondylar part)';

  @override
  String get detailTargetAdductorLongus => 'Adductor longus';

  @override
  String get detailTargetAdductorBrevis => 'Adductor brevis';

  @override
  String get detailTargetGracilis => 'Gracilis';

  @override
  String get detailTargetPectineus => 'Pectineus';

  @override
  String get detailTargetHipFlexors => 'Hip flexors';

  @override
  String get detailTargetIliopsoas => 'Iliopsoas';

  @override
  String get detailTargetIliacus => 'Iliacus';

  @override
  String get detailTargetPsoasMajor => 'Psoas major';

  @override
  String get detailTargetSartorius => 'Sartorius';

  @override
  String get detailTargetTensorFasciaeLatae => 'Tensor fasciae latae';

  @override
  String get detailTargetDeepHipRotators => 'Deep hip rotators';

  @override
  String get detailTargetPiriformis => 'Piriformis';

  @override
  String get detailTargetObturatorInternus => 'Obturator internus';

  @override
  String get detailTargetObturatorExternus => 'Obturator externus';

  @override
  String get detailTargetGemellusSuperior => 'Superior gemellus';

  @override
  String get detailTargetGemellusInferior => 'Inferior gemellus';

  @override
  String get detailTargetQuadratusFemoris => 'Quadratus femoris';

  @override
  String get detailTargetAnkleDorsiflexors => 'Ankle dorsiflexors';

  @override
  String get detailTargetLateralFibularis => 'Lateral fibularis muscles';

  @override
  String get detailTargetTibialisAnterior => 'Tibialis anterior';

  @override
  String get detailTargetTibialisPosterior => 'Tibialis posterior';

  @override
  String get detailTargetFibularisLongus => 'Fibularis longus';

  @override
  String get detailTargetFibularisBrevis => 'Fibularis brevis';

  @override
  String get detailTargetFibularisTertius => 'Fibularis tertius';

  @override
  String get detailTargetExtrinsicToeFlexors => 'Extrinsic toe flexors';

  @override
  String get detailTargetExtrinsicToeExtensors => 'Extrinsic toe extensors';

  @override
  String get detailTargetFlexorHallucisLongus => 'Flexor hallucis longus';

  @override
  String get detailTargetFlexorDigitorumLongus => 'Flexor digitorum longus';

  @override
  String get detailTargetExtensorHallucisLongus => 'Extensor hallucis longus';

  @override
  String get detailTargetExtensorDigitorumLongus => 'Extensor digitorum longus';

  @override
  String get detailTargetIntrinsicFootMuscles => 'Intrinsic foot muscles';

  @override
  String get detailTargetAbductorHallucis => 'Abductor hallucis';

  @override
  String get detailTargetFlexorHallucisBrevis => 'Flexor hallucis brevis';

  @override
  String get detailTargetAdductorHallucis => 'Adductor hallucis';

  @override
  String get detailTargetAbductorDigitiMinimiFoot => 'Abductor digiti minimi (foot)';

  @override
  String get detailTargetFlexorDigitiMinimiBrevisFoot => 'Flexor digiti minimi brevis (foot)';

  @override
  String get detailTargetFlexorDigitorumBrevis => 'Flexor digitorum brevis';

  @override
  String get detailTargetQuadratusPlantae => 'Quadratus plantae';

  @override
  String get detailTargetFootLumbricals => 'Foot lumbricals';

  @override
  String get detailTargetPlantarInterossei => 'Plantar interossei';

  @override
  String get detailTargetDorsalFootInterossei => 'Dorsal foot interossei';

  @override
  String get detailTargetExtensorDigitorumBrevis => 'Extensor digitorum brevis';

  @override
  String get detailTargetExtensorHallucisBrevis => 'Extensor hallucis brevis';

  @override
  String get detailRegionNeck => 'Neck';

  @override
  String get detailRegionHip => 'Hip';

  @override
  String get detailRegionFoot => 'Lower leg and foot';

  @override
  String get detailNoMatches => 'Nothing found';

  @override
  String get detailSelected => 'Selected';

  @override
  String get detailTargetGastrocnemius => 'Gastrocnemius';

  @override
  String get detailManageLabel => 'Rename or delete';

  @override
  String get detailDeleteLabel => 'Delete label?';

  @override
  String detailDeleteLabelBody(String name) {
    return '$name is removed from every exercise that uses it. Your workouts stay as they are.';
  }

  @override
  String detailCustomName(String name) {
    return '$name (yours)';
  }

  @override
  String detailDuplicateName(String name, String index) {
    return '$name ($index)';
  }

  @override
  String get detailLabelHint => 'Grip, mobility…';

  @override
  String detailCreateNamed(String name) {
    return 'Add “$name”';
  }

  @override
  String detailUnclassifiedSets(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count sets have no detail yet.',
      one: '1 set has no detail yet.',
    );
    return '$_temp0';
  }

  @override
  String get detailRenameLabel => 'Rename label';

  @override
  String get detailDeleteAction => 'Delete';

  @override
  String get detailPinTarget => 'Pin target';

  @override
  String get detailUnpinTarget => 'Unpin target';

  @override
  String get detailSaveTargets => 'Save targets';

  @override
  String get detailLast30Days => 'Last 30 days';

  @override
  String get detailPinnedTargets => 'Pinned targets';

  @override
  String get detailClearTargetFilter => 'Clear detailed target filter';

  @override
  String get routesTitle => 'Percorsi';

  @override
  String get routesImport => 'Importa percorso';

  @override
  String get routesSaved => 'Percorsi salvati';

  @override
  String get routesFromWorkouts => 'Percorsi negli allenamenti';

  @override
  String get routeLibraryEmpty => 'Importa un file GPX, FIT o ZIP per creare la tua raccolta di percorsi.';

  @override
  String get routesImportFailed => 'Impossibile importare il file selezionato.';

  @override
  String get routesNoRouteFound => 'Nessun percorso trovato nel file selezionato.';

  @override
  String routesImported(int count) {
    return 'Importati $count percorsi';
  }

  @override
  String get routesAttachWorkout => 'Collega all’allenamento';

  @override
  String get routesChooseWorkout => 'Scegli un allenamento con distanza';

  @override
  String get routesNoDistanceWorkouts =>
      'Aggiungi una distanza a un allenamento registrato prima di collegare un percorso.';

  @override
  String get routesAttached => 'Percorso collegato all’allenamento';

  @override
  String get routesRename => 'Rinomina percorso';

  @override
  String get routesDeleteTitle => 'Eliminare il percorso salvato?';

  @override
  String get routesDeleteBody =>
      'Il percorso salvato verrà rimosso. Gli allenamenti che lo usano manterranno i propri dati del percorso.';

  @override
  String get routesReplaceTitle => 'Sostituire il percorso dell’allenamento?';

  @override
  String get routesReplaceBody =>
      'Questo allenamento ha già un percorso. Vuoi sostituirlo con questo percorso salvato?';
}
