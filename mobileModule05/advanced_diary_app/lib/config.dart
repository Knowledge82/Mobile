// Números y textos que conviene cambiar en un solo sitio.

// Límites de longitud (los mismos números están en firestore.rules: la base los comprueba sola,
// incluso si alguien se salta la app).
const int maxTitleLength = 100;
const int maxContentLength = 5000;

// Cuánto esperamos la confirmación del servidor para una escritura, antes de decir
// «guardado en el dispositivo, se enviará cuando haya red».
const Duration writeConfirmationTimeout = Duration(seconds: 8);

// Cuántas entradas recientes muestra el perfil (enunciado del módulo 05: «las últimas 2»).
const int profileLastEntriesCount = 2;
