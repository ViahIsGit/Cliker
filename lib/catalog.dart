final upgrades =
    'Patas Fortalecidas|Presas Afiadas|Reflexos Aprimorados|Seda Reforçada|Precisão Absoluta|Instinto Predador|Toque Duplo|Toque Crítico|Pequena Aranha|Teia Automática|Casulo Produtor|Colônia de Aranhas|Ninho de Seda|Fazenda de Insetos|Fábrica de Seda|Laboratório Aracnídeo|Império das Teias|Núcleo Infinito|Magnetismo|Captura Automática|Frenesi Prolongado|Duplicação de Seda|Manipulação do Tempo|Regeneração de Combo|Sorte Aracnídea|Pinças de prata|Fio trançado|Garras lunares|Veneno astral|Mordida dupla|Seda de aço|Patas de vidro|Dança orbital|Instinto lunar|Eco infinito|Berçário|Coletor de orvalho|Jardim de seda|Tear elétrico|Torre de vigia|Rede subterrânea|Usina lunar|Satélite|Nebulosa|Galáxia|Portal|Constelação|Enxame astral|Multiverso|Eternidade'
        .split('|');
final wear =
    'Cartola|Coroa|Boné|Chapéu de bruxa|Capacete espacial|Óculos escuros|Óculos de leitura|Fones de ouvido|Máscara|Monóculo|Gravata|Laço|Cachecol|Colar de pérolas|Medalhão|Pequenas asas|Asas de fada|Asas noturnas|Asas de cristal|Asas celestiais|Auréola|Estrelas|Satélites|Fases da lua|Eclipse|Flor|Coração|Diamante|Lua crescente|Olho secreto'
        .split('|');
const rarity = [
  1,
  3,
  0,
  2,
  4,
  0,
  1,
  2,
  3,
  4,
  0,
  1,
  2,
  3,
  4,
  0,
  1,
  2,
  3,
  5,
  0,
  1,
  2,
  3,
  5,
  0,
  1,
  2,
  3,
  5,
];
final grades = 'Comum|Incomum|Raro|Épico|Lendário|Secreto'.split('|');
final environments =
    'Quarto Minimalista|Jardim Nebuloso|Floresta Silenciosa|Biblioteca Abandonada|Estufa de Vidro|Caverna de Cristais|Cidade Chuvosa|Observatório Lunar|Espaço Infinito|Dimensão de Seda'
        .split('|');
final stages =
    'Recém-Nascida|Doméstica|Tecelã|Caçadora|Prateada|Fantasma|de Obsidiana|Lunar|Astral|Suprema'
        .split('|');
final branches =
    'Poder|Velocidade|Automação|Sorte|Multiplicadores|Produção offline|Evolução|Habilidades especiais'
        .split('|');
final perks = [
  '+25% por toque',
  '+10% de duração do combo',
  '+25% por segundo',
  '+3% de chance de cristal',
  '+20% de Seda',
  '+2 h de produção offline',
  '+1 XP por toque',
  '+2 s de Frenesi',
];
final games = 'Captura rápida|Tecer a teia|Fuga da chuva|Memória aracnídea'
    .split('|');
final events =
    'Chuva de insetos|Superprodução|Eclipse|Casulo misterioso|Teia infinita'
        .split('|');
final eventRules = [
  'Capture insetos em sequência',
  'Produção automática ×5',
  'Seda por toque ×3',
  'Abra o casulo antes que ele suma',
  'Combo mínimo ×5',
];
final skillInfo = [
  'Tempo extra de captura (s)',
  'Chance de captura automática (%)',
  'Duração extra do Frenesi (s)',
  'Bônus de Seda (%)',
  'Limite offline extra (h)',
  'Tolerância do combo (ms)',
  'Chance extra de cristal (%)',
];
int group(int i) => i < 8 || i >= 25 && i < 35
    ? 0
    : i >= 18 && i < 25
    ? 2
    : 1;
int rank(int i) => i < 8
    ? i
    : i < 18
    ? i - 8
    : i < 25
    ? i - 18
    : i < 35
    ? i - 17
    : i - 25;
final goals = [
  [1, 100, 1000, 5000, 10000, 25000, 100000, 500000],
  [100, 1000, 10000, 100000, 1000000, 100000000, 1000000000, 1000000000000],
  [10, 25, 50, 100, 250, 500, 750, 1000],
  [1, 5, 10, 30, 50, 100, 500, 1000],
  [1, 10, 25, 50, 100, 250, 500, 1000],
  [1, 2, 3, 4, 5, 6, 7, 9],
  [1, 2, 3, 4, 5, 10, 20, 50],
  [1, 3, 5, 8, 12, 18, 24, 30],
  [1, 4, 10, 20, 40, 60, 80, 100],
  [1, 4, 8, 16, 32, 64, 128, 256],
];
final labels =
    'Toques|Seda produzida|Maior combo|Insetos capturados|Melhorias compradas|Evoluções|Renascimentos|Cosméticos|Minijogos|Mariposas'
        .split('|');
String medalName(int i) =>
    const {
      0: 'Primeiro Fio',
      1: 'Cem Toques',
      2: 'Mil Toques',
      7: 'Mestre das Teias',
      12: 'Milionário da Seda',
      15: 'Império de Seda',
      16: 'Oito Patas, Um Destino',
      32: 'Arquiteto Aracnídeo',
      55: 'Além do Infinito',
      72: 'Caçador de Mariposas',
    }[i] ??
    '${['Tecelão', 'Fortuna', 'Ritmo', 'Predador', 'Arquiteto', 'Metamorfose', 'Imortal', 'Estilista', 'Atleta', 'Luar'][i ~/ 8]} ${['I', 'II', 'III', 'IV', 'V', 'VI', 'VII', 'VIII'][i % 8]}';
