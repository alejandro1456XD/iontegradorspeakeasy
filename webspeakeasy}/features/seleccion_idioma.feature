# language: es
Característica: Selección de idioma
  Como nuevo usuario de Speakeasy
  Quiero elegir el idioma que voy a aprender
  Para que la aplicación me muestre el contenido en ese idioma

  Escenario: Elegir japonés en la primera visita
    Dado que soy un usuario nuevo sin idioma guardado
    Cuando visito la aplicación
    Entonces veo la pantalla de bienvenida con las opciones de idioma
    Cuando elijo el idioma "Japonés"
    Entonces la aplicación guarda "ja" como idioma elegido
    Y veo la pantalla de inicio en japonés

  Escenario: No volver a mostrar la bienvenida si ya hay un idioma guardado
    Dado que ya elegí el idioma "ja" anteriormente
    Cuando visito la aplicación
    Entonces no veo la pantalla de bienvenida
