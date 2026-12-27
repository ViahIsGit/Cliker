part of 'main.dart';

String english(String input) {
  const strings = {
    'Jogar': 'Play',
    'Continuar': 'Continue',
    'Perfil': 'Profile',
    'Áudio': 'Sound',
    'Início': 'Home',
    'Configurações': 'Settings',
    'Melhorias': 'Upgrades',
    'Coleção': 'Collection',
    'Conquistas': 'Achievements',
    'Estatísticas': 'Statistics',
    'Estilo': 'Style',
    'Recompensa diária': 'Daily reward',
    'Missões': 'Quests',
    ' Salvo': ' Saved',
    'Evolução': 'Evolution',
    'Ambientes': 'Scenes',
    'Usar': 'Equip',
    'Remover': 'Remove',
    'Salvar conjunto': 'Save outfit',
    'Toque': 'Tap',
    'Habilidades': 'Powers',
    'Automação': 'Idle',
    'Desafios': 'Challenges',
    'Captura rápida': 'Quick catch',
    'Tecer a teia': 'Weave the web',
    'Memória aracnídea': 'Spider memory',
    'Fuga da chuva': 'Rain escape',
    'Recolher': 'Collect',
    'Tema': 'Theme',
    'Idioma': 'Language',
    'Claro': 'Light',
    'Escuro': 'Dark',
    'Sistema': 'System',
    'Volume dos efeitos': 'Effects volume',
    'Intensidade das animações': 'Motion intensity',
    'Vibração': 'Haptics',
    'Reduzir movimento': 'Reduce motion',
    'Abertura animada': 'Animated intro',
    'Partículas': 'Particles',
    'Economia de bateria': 'Battery saver',
    'Cenários detalhados': 'Detailed scenery',
    'Abreviar números': 'Compact numbers',
    'Progresso': 'Progress',
    'Exportar progresso': 'Export save',
    'Importar progresso': 'Import save',
    'Restaurar configurações': 'Reset settings',
    'Apagar progresso': 'Delete save',
    'Créditos e licenças': 'Credits and licenses',
    'Confirmar': 'Confirm',
    'Cancelar': 'Cancel',
    'Apagar todo o progresso deste dispositivo?':
        'Delete all progress on this device?',
    'Nome': 'Name',
    'Título': 'Title',
    'Salvar': 'Save',
    'Renascimento': 'Rebirth',
    'Pontos': 'Points',
    'Jogar de novo': 'Play again',
    'Sua vez': 'Your turn',
    'Recebido': 'Claimed',
    'Minijogos': 'Minigames',
    'Eventos': 'Events',
    'Tempo de jogo': 'Play time',
    'Produção recorde': 'Best output',
    'Ranking local': 'Local ranking',
    'Sem partidas': 'No games yet',
    'Editar perfil': 'Edit profile',
    'Produzir Seda': 'Produce silk',
    'Teia do dia': 'Daily web',
    'Sincronizar desafio': 'Sync challenge',
    'Sem parar': 'Nonstop',
    'Caçada semanal': 'Weekly hunt',
    'Minijogos e eventos': 'Minigames and events',
  };
  if (strings.containsKey(input)) return strings[input]!;
  if (catalogEN.containsKey(input)) return catalogEN[input]!;
  for (final stage in stages) {
    if (input.contains(stage)) {
      input = input.replaceAll(stage, catalogEN[stage]!);
    }
  }
  return input
      .replaceAll('Bloqueado', 'Locked')
      .replaceAll('Mariposa prateada', 'Silver moth')
      .replaceAll('Melhorar', 'Improve')
      .replaceAll('Evoluir', 'Evolve')
      .replaceAll('Requer nível', 'Requires level')
      .replaceAll('Essência de Seda', 'Silk essence')
      .replaceAll('Recorde', 'Best')
      .replaceAll('Recolher', 'Claim')
      .replaceAll('Frenesi', 'Frenzy')
      .replaceAll('Renascer', 'Rebirth')
      .replaceAll('Toques', 'Taps')
      .replaceAll('Insetos', 'Insects')
      .replaceAll('toque', 'tap')
      .replaceAll('por tap', 'per tap')
      .replaceAll('Seda', 'Silk')
      .replaceAll('por toque', 'per tap')
      .replaceAll('Nv.', 'Lv.')
      .replaceAll('Aranha', 'Spider')
      .replaceAll('Teia Viva', 'Living web')
      .replaceAll('ciclos', 'cycles')
      .replaceAll('Comprar', 'Buy')
      .replaceAll('fragmentos', 'shards')
      .replaceAll('cristais', 'crystals');
}

Map<String, String> translations(List<String> keys, String english) =>
    Map.fromIterables(keys, english.split('|'));
final catalogEN = {
  ...translations(
    upgrades,
    'Strengthened legs|Sharp fangs|Quick reflexes|Reinforced silk|Perfect aim|Predator instinct|Double tap|Critical tap|Tiny spider|Automatic web|Spinning cocoon|Spider colony|Silk nest|Insect farm|Silk factory|Spider lab|Web empire|Infinite core|Magnetism|Automatic catch|Extended frenzy|Silk duplication|Time control|Combo recovery|Spider luck|Silver pincers|Braided thread|Moon claws|Astral venom|Double bite|Steel silk|Glass legs|Orbital dance|Moon instinct|Infinite echo|Nursery|Dew collector|Silk garden|Electric loom|Watchtower|Underground web|Moon plant|Satellite|Nebula|Galaxy|Portal|Constellation|Astral swarm|Multiverse|Eternity',
  ),
  ...translations(
    wear,
    'Top hat|Crown|Cap|Witch hat|Space helmet|Sunglasses|Reading glasses|Headphones|Mask|Monocle|Tie|Bow|Scarf|Pearl necklace|Locket|Tiny wings|Fairy wings|Night wings|Crystal wings|Celestial wings|Halo|Stars|Satellites|Moon phases|Eclipse|Flower|Heart|Diamond|Crescent|Secret eye',
  ),
  ...translations(grades, 'Common|Uncommon|Rare|Epic|Legendary|Secret'),
  ...translations(
    environments,
    'Minimalist room|Foggy garden|Silent forest|Abandoned library|Glass greenhouse|Crystal cave|Rainy city|Lunar observatory|Infinite space|Silk dimension',
  ),
  ...translations(
    stages,
    'Hatchling|House|Weaver|Hunter|Silver|Ghost|Obsidian|Lunar|Astral|Supreme',
  ),
  ...translations(
    branches,
    'Power|Speed|Automation|Luck|Multipliers|Offline production|Evolution|Special abilities',
  ),
  ...translations(
    perks,
    '+25% per tap|+10% combo duration|+25% per second|+3% crystal chance|+20% silk|+2 h offline production|+1 XP per tap|+2 s frenzy',
  ),
  ...translations(
    labels,
    'Taps|Silk produced|Best combo|Bugs caught|Upgrades bought|Evolutions|Rebirths|Cosmetics|Minigames|Moths',
  ),
  ...translations(
    events,
    'Insect rain|Overproduction|Eclipse|Mystery cocoon|Infinite web',
  ),
  ...translations(
    eventRules,
    'Catch insects in a row|Idle production ×5|Silk per tap ×3|Open the cocoon before it disappears|Minimum combo ×5',
  ),
  ...translations(
    skillInfo,
    'Extra catch time (s)|Auto catch chance (%)|Extra frenzy duration (s)|Silk bonus (%)|Extra offline time (h)|Combo tolerance (ms)|Extra crystal chance (%)',
  ),
  'Patas': 'Legs',
  'Aumenta a Seda por toque': 'Increases silk per tap',
  'Produz Seda automaticamente': 'Produces silk automatically',
  'Seda insuficiente': 'Not enough silk',
  'Seda gasta': 'Silk spent',
  'Seda por minuto': 'Silk per minute',
  'Máx.': 'Max',
  'Cabeça': 'Head',
  'Rosto': 'Face',
  'Pescoço': 'Neck',
  'Asas': 'Wings',
  'Órbita': 'Orbit',
  'Emblema': 'Emblem',
  'Salvar conjunto': 'Save outfit',
  'Em uso': 'In use',
  'Desbloqueada': 'Unlocked',
  'Metamorfoses': 'Transformations',
  'Capture mariposas': 'Catch moths',
  'Mariposa prateada': 'Silver moth',
  'Ativo': 'Active',
  'Jogue por dois minutos': 'Play for two minutes',
  'Conjunto salvo': 'Outfit saved',
  'Dados inválidos': 'Invalid data',
  'Copiar para a área de transferência': 'Copy to clipboard',
  'Ler da área de transferência': 'Read clipboard',
  'Progresso copiado': 'Progress copied',
  'Desafio confirmado': 'Challenge confirmed',
  'Sites indisponível · desafio local ativo':
      'Sites unavailable · local challenge active',
  'Toque nos insetos antes que o tempo acabe.':
      'Tap the bugs before time runs out.',
  'Passe pelos nove pontos uma vez. Ligue vizinhos sem atravessar as barras.':
      'Visit each dot once. Connect neighbors without crossing the bars.',
  'Toque em uma das três faixas para fugir da chuva.':
      'Tap a lane to dodge the rain.',
  'Observe os sinais e repita a sequência.':
      'Watch the signals and repeat the sequence.',
  'Desfazer fios': 'Undo threads',
  'Sem limite de tempo': 'No time limit',
  'Observe': 'Watch',
  'Enquanto você dormia': 'While you were away',
  'Renascer?': 'Rebirth?',
  'Requer 1.000.000 de Seda': 'Requires 1,000,000 silk',
  'Você perde o saldo de Seda, melhorias da loja, combo, carga, capturas pendentes e efeitos temporários. Mantém nível, XP, evolução, cristais, fragmentos, ambientes, cosméticos, conquistas, missões, estatísticas, essência e árvore.':
      'You lose silk, shop upgrades, combo, charge, pending catches and temporary effects. You keep your level, XP, evolution, crystals, shards, scenes, cosmetics, achievements, quests, statistics, essence and skill tree.',
};
