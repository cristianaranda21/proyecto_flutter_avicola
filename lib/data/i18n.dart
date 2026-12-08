import '../data/app_state.dart';

class AppI18n {
  AppI18n._();

  static const Map<String, Map<String, String>> _translations = {
    // Navigation / Titles
    'Inicio': {'en': 'Home', 'pt': 'Início'},
    'Gestión de Usuarios': {
      'en': 'User Management',
      'pt': 'Gestão de Usuários',
    },
    'Administrar lotes': {'en': 'Manage Batches', 'pt': 'Gerenciar Lotes'},
    'Registro de Galpones': {
      'en': 'Poultry House Records',
      'pt': 'Cadastro de Galpões',
    },
    'Control y seguimiento de lotes.': {
      'en': 'Batch tracking and management.',
      'pt': 'Controle e acompanhamento dos lotes.',
    },
    'Producción Diaria': {'en': 'Daily Production', 'pt': 'Produção Diária'},
    'Clasificación de Huevos': {
      'en': 'Egg Classification',
      'pt': 'Classificação de Ovos',
    },
    'Mortalidad': {'en': 'Mortality', 'pt': 'Mortalidade'},
    'Morbilidad': {'en': 'Morbidity', 'pt': 'Morbidade'},
    'Tratamiento': {'en': 'Treatment', 'pt': 'Tratamento'},
    'Reportes': {'en': 'Reports', 'pt': 'Relatórios'},
    'Finanzas': {'en': 'Finances', 'pt': 'Finanças'},
    'Notificaciones': {'en': 'Notifications', 'pt': 'Notificações'},
    'Mi Perfil': {'en': 'My Profile', 'pt': 'Meu Perfil'},
    'Configuración': {'en': 'Settings', 'pt': 'Configurações'},
    'Registros': {'en': 'Records', 'pt': 'Registros'},
    'Generación de reportes': {
      'en': 'Generate reports',
      'pt': 'Gerar relatórios',
    },
    'Administra usuarios y sus accesos.': {
      'en': 'Manage users and their access.',
      'pt': 'Gerencie usuários e seus acessos.',
    },
    'Roles': {'en': 'Roles', 'pt': 'Funções'},
    'Añadir Usuario': {'en': 'Add User', 'pt': 'Adicionar usuário'},
    'Filtra datos y consulta indicadores de la granja.': {
      'en': 'Filter data and view farm indicators.',
      'pt': 'Filtre os dados e veja os indicadores da granja.',
    },
    'Controla producción, salud y reportes desde un solo lugar.': {
      'en': 'Manage production, health, and reports in one place.',
      'pt': 'Gerencie produção, saúde e relatórios em um só lugar.',
    },
    'Ver todos': {'en': 'View all', 'pt': 'Ver todos'},
    '¡Bienvenido, ': {'en': 'Welcome, ', 'pt': 'Bem-vindo, '},
    'Buenos días, ': {'en': 'Good morning, ', 'pt': 'Bom dia, '},
    'Buenas tardes, ': {'en': 'Good afternoon, ', 'pt': 'Boa tarde, '},
    'Buenas noches, ': {'en': 'Good evening, ', 'pt': 'Boa noite, '},
    'En línea': {'en': 'Online', 'pt': 'Online'},
    'Bienvenido al sistema de gestión avícola AVISENA. Desde aquí podrás administrar la producción, monitorear la salud de las aves, registrar eventos importantes y consultar reportes de la granja.': {
      'en':
          'Welcome to the AVISENA poultry management system. From here, you can manage production, monitor flock health, record important events, and view farm reports.',
      'pt':
          'Bem-vindo ao sistema de gestão avícola AVISENA. Aqui você pode administrar a produção, monitorar a saúde das aves, registrar eventos importantes e consultar os relatórios da granja.',
    },
    'Reportes Semanales': {'en': 'Weekly Reports', 'pt': 'Relatórios Semanais'},
    'Alertas de Alimento': {'en': 'Feed Alerts', 'pt': 'Alertas de Ração'},
    'Salud del Sistema': {'en': 'System Health', 'pt': 'Saúde do Sistema'},
    'Aún no hay reportes registrados.': {
      'en': 'No reports have been recorded yet.',
      'pt': 'Ainda não há relatórios registrados.',
    },
    'TIPO': {'en': 'TYPE', 'pt': 'TIPO'},
    'USUARIO': {'en': 'USER', 'pt': 'USUÁRIO'},
    'FECHA': {'en': 'DATE', 'pt': 'DATA'},
    'ESTADO': {'en': 'STATUS', 'pt': 'STATUS'},
    'Completado': {'en': 'Completed', 'pt': 'Concluído'},
    'Pendiente': {'en': 'Pending', 'pt': 'Pendente'},
    'Producción': {'en': 'Production', 'pt': 'Produção'},
    'Clasificación': {'en': 'Classification', 'pt': 'Classificação'},
    // Common Actions
    'Ver': {'en': 'View', 'pt': 'Ver'},
    'Ver detalles': {'en': 'View details', 'pt': 'Ver detalhes'},
    'Editar': {'en': 'Edit', 'pt': 'Editar'},
    'Eliminar': {'en': 'Delete', 'pt': 'Excluir'},
    'Guardar': {'en': 'Save', 'pt': 'Salvar'},
    'Cancelar': {'en': 'Cancel', 'pt': 'Cancelar'},
    'Cerrar': {'en': 'Close', 'pt': 'Fechar'},
    'Filtrar': {'en': 'Filter', 'pt': 'Filtrar'},
    'Exportar': {'en': 'Export', 'pt': 'Exportar'},
    'Buscar': {'en': 'Search', 'pt': 'Buscar'},
    'Cerrar sesión': {'en': 'Log out', 'pt': 'Encerrar sessão'},
    'No hay datos suficientes para generar el gráfico.': {
      'en': 'There is not enough data to generate the chart.',
      'pt': 'Não há dados suficientes para gerar o gráfico.',
    },
    'Producción de huevos': {'en': 'Egg production', 'pt': 'Produção de ovos'},
    'Clasificación de huevos': {
      'en': 'Egg classification',
      'pt': 'Classificação de ovos',
    },
    'Mortalidad de aves': {'en': 'Bird mortality', 'pt': 'Mortalidade de aves'},
    'Morbilidad de aves': {'en': 'Bird morbidity', 'pt': 'Morbidade de aves'},
    'Todos los galpones': {
      'en': 'All poultry houses',
      'pt': 'Todos os galpões',
    },
    'Filtros del reporte': {
      'en': 'Report filters',
      'pt': 'Filtros do relatório',
    },
    'Selecciona los criterios para generar el reporte.': {
      'en': 'Choose the criteria to generate the report.',
      'pt': 'Selecione os critérios para gerar o relatório.',
    },
    'Tipo de reporte': {'en': 'Report type', 'pt': 'Tipo de relatório'},
    'Galpón': {'en': 'Poultry house', 'pt': 'Galpão'},
    'Fecha de inicio': {'en': 'Start date', 'pt': 'Data inicial'},
    'Fecha de fin': {'en': 'End date', 'pt': 'Data final'},
    'Generar reporte': {'en': 'Generate report', 'pt': 'Gerar relatório'},
    'Comportamiento del reporte': {
      'en': 'Report trend',
      'pt': 'Tendência do relatório',
    },
    'Detalle de registros': {
      'en': 'Record details',
      'pt': 'Detalhes dos registros',
    },
    'Registros encontrados según los filtros seleccionados': {
      'en': 'Records matching the selected filters',
      'pt': 'Registros encontrados com os filtros selecionados',
    },
    'Exportar PDF': {'en': 'Export PDF', 'pt': 'Exportar PDF'},
    'No hay datos para mostrar.': {
      'en': 'There is no data to display.',
      'pt': 'Não há dados para exibir.',
    },
    'Reporte de': {'en': 'Report for', 'pt': 'Relatório de'},
    'Galpón:': {'en': 'Poultry house:', 'pt': 'Galpão:'},
    'Período:': {'en': 'Period:', 'pt': 'Período:'},
    'Sin inicio': {'en': 'No start date', 'pt': 'Sem data inicial'},
    'Sin fin': {'en': 'No end date', 'pt': 'Sem data final'},
    'Fecha': {'en': 'Date', 'pt': 'Data'},
    'Cantidad': {'en': 'Quantity', 'pt': 'Quantidade'},
    'Total:': {'en': 'Total:', 'pt': 'Total:'},
    'GALPÓN': {'en': 'POULTRY HOUSE', 'pt': 'GALPÃO'},
    'CANTIDAD': {'en': 'QUANTITY', 'pt': 'QUANTIDADE'},

    // Report Summary
    'Resumen del reporte': {
      'en': 'Report Summary',
      'pt': 'Resumo do Relatório',
    },
    'Indicadores obtenidos a partir de los datos seleccionados.': {
      'en': 'Indicators calculated from selected data.',
      'pt': 'Indicadores obtidos a partir dos dados selecionados.',
    },
    'Total': {'en': 'Total', 'pt': 'Total'},
    'Promedio': {'en': 'Average', 'pt': 'Média'},
    'Máximo': {'en': 'Maximum', 'pt': 'Máximo'},
    'Mínimo': {'en': 'Minimum', 'pt': 'Mínimo'},

    // Configuration Page
    'Configuración del Sistema': {
      'en': 'System Settings',
      'pt': 'Configurações do Sistema',
    },
    'Ajusta el tema, el idioma y tus preferencias.': {
      'en': 'Set the theme, language, and preferences.',
      'pt': 'Ajuste o tema, o idioma e suas preferências.',
    },
    'Restablecer Valores': {'en': 'Reset Values', 'pt': 'Redefinir Valores'},
    'Guardar Cambios': {'en': 'Save Changes', 'pt': 'Salvar Alterações'},
    'Apariencia': {'en': 'Appearance', 'pt': 'Aparência'},
    'Elige el aspecto de la aplicación.': {
      'en': 'Choose application appearance.',
      'pt': 'Escolha a aparência do aplicativo.',
    },
    'Preferencia Local': {'en': 'Local Preference', 'pt': 'Preferência Local'},
    'Modo Claro': {'en': 'Light Mode', 'pt': 'Modo Claro'},
    'Modo Oscuro': {'en': 'Dark Mode', 'pt': 'Modo Escuro'},
    'Automático': {'en': 'Automatic', 'pt': 'Automático'},
    'Idioma': {'en': 'Language', 'pt': 'Idioma'},
    'Recordar sesión activa en este dispositivo': {
      'en': 'Remember active session on this device',
      'pt': 'Lembrar sessão ativa neste dispositivo',
    },
    'Notificaciones de escritorio': {
      'en': 'Desktop notifications',
      'pt': 'Notificações na área de trabalho',
    },
    'Auto-guardado': {'en': 'Auto-save', 'pt': 'Salvamento automático'},
    'Guarda borradores automáticamente cada 60 segundos.': {
      'en': 'Automatically saves drafts every 60 seconds.',
      'pt': 'Salva rascunhos automaticamente a cada 60 segundos.',
    },

    // Dashboard
    'Reportes Recientes': {'en': 'Recent Reports', 'pt': 'Relatórios Recentes'},
    'Actividad Reciente': {'en': 'Recent Activity', 'pt': 'Atividade Recente'},
    'Usuarios Activos': {'en': 'Active Users', 'pt': 'Usuários Ativos'},
    'Galpones': {'en': 'Poultry Houses', 'pt': 'Galpões'},
    'Producción Hoy': {'en': 'Production Today', 'pt': 'Produção Hoje'},
    'Mortalidad (Sem)': {'en': 'Mortality (Wk)', 'pt': 'Mortalidade (Sem)'},
    'Sistema de Gestión Avícola': {
      'en': 'Poultry Management System',
      'pt': 'Sistema de Gestão Avícola',
    },

    // Notifications
    'Centro de Notificaciones': {
      'en': 'Notification Center',
      'pt': 'Central de Notificações',
    },
    'Marcar todo como leído': {
      'en': 'Mark all as read',
      'pt': 'Marcar tudo como lido',
    },
    'Limpiar leídas': {'en': 'Clear read', 'pt': 'Limpar lidas'},
    'Todas': {'en': 'All', 'pt': 'Todas'},
    'No leídas': {'en': 'Unread', 'pt': 'Não lidas'},
    'Críticas': {'en': 'Critical', 'pt': 'Críticas'},
    'No hay notificaciones en esta categoría.': {
      'en': 'No notifications in this category.',
      'pt': 'Não há notificações nesta categoria.',
    },
    'Ir al módulo': {'en': 'Go to module', 'pt': 'Ir para o módulo'},
    'Marcar como leída': {'en': 'Mark as read', 'pt': 'Marcar como lida'},
    'Marcar como no leída': {
      'en': 'Mark as unread',
      'pt': 'Marcar como não lida',
    },
    'Entendido': {'en': 'Got it', 'pt': 'Entendido'},
    'Leída': {'en': 'Read', 'pt': 'Lida'},
    'No leída': {'en': 'Unread', 'pt': 'Não lida'},

    // Render / Server Connection
    'Conexión al Servidor (Render)': {
      'en': 'Server Connection (Render)',
      'pt': 'Conexão com o Servidor (Render)',
    },
    'Sincronizar': {'en': 'Sync', 'pt': 'Sincronizar'},
    'Probar conexión': {'en': 'Test connection', 'pt': 'Testar conexão'},
  };

  static String translate(String key, String langCode) {
    if (langCode == 'es') return key;
    return _translations[key]?[langCode] ?? key;
  }
}

extension AppI18nExtension on String {
  String get tr => AppI18n.translate(this, AppState.instance.languageCode);
}
