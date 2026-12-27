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
  return strings[input] ??
      input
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
