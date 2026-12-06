export const icons = {
  get_app: 'M19 9h-4V3H9v6H5l7 7 7-7zM5 18v2h14v-2H5z',
  school: 'M5 13.18v4L12 21l7-3.82v-4L12 17l-7-3.82zM12 3 1 9l11 6 9-4.91V17h2V9L12 3z',
  description: 'M14 2H6c-1.1 0-1.99.9-1.99 2L4 20c0 1.1.89 2 1.99 2H18c1.1 0 2-.9 2-2V8l-6-6zm2 16H8v-2h8v2zm0-4H8v-2h8v2zm-3-5V3.5L18.5 9H13z',
  help: 'M12 2C6.48 2 2 6.48 2 12s4.48 10 10 10 10-4.48 10-10S17.52 2 12 2zm1 17h-2v-2h2v2zm2.07-7.75-.9.92C13.45 12.9 13 13.5 13 15h-2v-.5c0-1.1.45-2.1 1.17-2.83l1.24-1.26c.37-.36.59-.86.59-1.41 0-1.1-.9-2-2-2s-2 .9-2 2H8c0-2.21 1.79-4 4-4s4 1.79 4 4c0 .88-.36 1.68-.93 2.25z',
  currency_ruble: 'M13.5 3H7v9H5v2h2v2H5v2h2v3h2v-3h4v-2H9v-2h4.5c3.04 0 5.5-2.46 5.5-5.5S16.54 3 13.5 3zm0 9H9V5h4.5C15.43 5 17 6.57 17 8.5S15.43 12 13.5 12z',
  view_list: 'M3 14h4v-4H3v4zm0 5h4v-4H3v4zM3 9h4V5H3v4zm5 5h13v-4H8v4zm0 5h13v-4H8v4zM8 5v4h13V5H8z',
  email: 'M20 4H4c-1.1 0-1.99.9-1.99 2L2 18c0 1.1.9 2 2 2h16c1.1 0 2-.9 2-2V6c0-1.1-.9-2-2-2zm0 4-8 5-8-5V6l8 5 8-5v2z'
}

export const menuLinks = [
  { label: 'Обучение', to: '/courses' },
  { label: 'Расписание', to: '/schedules' },
  { label: 'Проекты', to: '/projects' },
  { label: 'Все сервисы', to: '/services' },
  { label: 'Финансы', to: '/services/payment' },
  { label: 'Посещаемость', to: '/attendance' }
]

export const startData = {
  user: {
    firstName: 'Иван'
  },
  columns: [
    [
      {
        id: 'documents',
        title: 'Выдача документов по запросу',
        icon: 'get_app',
        links: [
          { label: 'Справка об обучении', to: '/services/statements/3' },
          { label: 'Выписка из приказа', to: '/services/statements/6' }
        ]
      },
      {
        id: 'education',
        title: 'Обучение',
        icon: 'school',
        links: [
          { label: 'Учебный план и сессии', to: '/courses' },
          { label: 'Отметка посещаемости', to: '/attendance' },
          { label: 'Активация Macmillian', to: '/stub/macmillan' },
          { label: 'Скачать зачетную книжку', to: '/courses' },
          { label: 'Заявление на повышение оценки', to: '/services/statements/14/start' }
        ]
      }
    ],
    [
      {
        id: 'hr',
        title: 'Кадровые сервисы',
        icon: 'description',
        links: [
          { label: 'Предоставление академического отпуска', to: '/services/statements/1' },
          { label: 'Заявление на перевод в другой вуз', to: '/services/statements/20/start' },
          { label: 'Заявление на предоставление каникул (последипломный отпуск)', to: '/services/statements/22/start' },
          { label: 'Заявление о переносе государственного экзамена защиты выпускной квалификационной работы', to: '/services/statements/21/start' },
          { label: 'Заявление о переводе с одной образовательной программы на другую (с одной формы обучения на другую)', to: '/services/statements/8/start' },
          { label: 'Заявления о переводе на обучение по индивидуальному учебному плану', to: '/services/statements/2/start' }
        ]
      }
    ],
    [
      {
        id: 'reference',
        title: 'Справочные материалы',
        icon: 'help',
        links: [
          { label: 'График учебного процесса', to: '/stub/education-calendars' },
          { label: 'Полный список образовательных программ', to: '/stub/all-specs' },
          { label: 'Нормативные документы ТГУ', to: '/stub/documents' },
          { label: 'Инструкция по работе в "Росдистант"', to: '/stub/rosdistant-guide' },
          { label: 'Справка по ЭБС «IPRbooks»', to: '/stub/iprbooks' },
          { label: 'Справка по ЭБС «Лань»', to: '/stub/lan' },
          { label: 'Справка по БРС', to: '/stub/brs' }
        ]
      }
    ],
    [
      {
        id: 'finance',
        title: 'Мои финансы',
        icon: 'currency_ruble',
        links: [
          { label: 'Оплата и начисления', to: '/services/payment' }
        ]
      },
      {
        id: 'general',
        title: 'Общие сервисы',
        icon: 'view_list',
        links: [
          { label: 'Сменить пароль', to: '/profile' },
          { label: 'Сменить контактные данные', to: '/profile' },
          { label: 'Перейти в личную корпоративную почту', to: '/stub/mail' },
          { label: '«Цифровой кампус»', to: '/stub/digital-campus' }
        ]
      },
      {
        id: 'contact',
        title: 'Связь с нами',
        icon: 'email',
        links: [
          { label: 'Оставить запрос в службу поддержки', to: '/services/support' },
          { label: 'Обращение к ректору', to: '/stub/rector' },
          { label: 'Горячая линия', to: '/stub/hotline' }
        ]
      }
    ]
  ],
  archive: [
    { id: 21091, title: 'Справка об обучении', date: '04.06.2026', to: '/services/request/21091' },
    { id: 19090, title: 'Справка об обучении', date: '25.03.2026', to: '/services/request/19090' },
    { id: 15973, title: 'Справка об обучении', date: '16.01.2026', to: '/services/request/15973' }
  ],
  notifications: [
    {
      id: 1,
      unread: true,
      datetime: '01.12.2026 | 09:47',
      title: '«Качество образования»',
      body: 'Уважаемые обучающиеся ТГУ!\n\nНа платформе «Неравнодушный человек» стартовал опрос «Качество образования».\n\nМы хотим узнать, как студенты воспринимают качество образования и какие возможности для развития видят в своем университете.\n\nПринять участие в опросе можно по 15 декабря включительно.'
    },
    {
      id: 2,
      unread: false,
      datetime: '01.12.2026 | 07:51',
      title: '«ЖИВАЯ НИТЬ ПОКОЛЕНИЙ»',
      body: 'МЕЖДУНАРОДНЫЙ КОНКУРС-ФЕСТИВАЛЬ ИСТОРИЧЕСКОГО И КУЛЬТУРНОГО НАСЛЕДИЯ.'
    }
  ]
}
