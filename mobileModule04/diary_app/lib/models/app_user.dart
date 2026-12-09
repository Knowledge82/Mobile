// Usuario que ha iniciado sesión, tal como lo ve la app. Es una clase NUESTRA, no
// firebase_auth.User: las pantallas no saben nada de Firebase, por eso se pueden
// probar con dobles, sin internet y sin proyecto de Firebase.
class AppUser {
  const AppUser({required this.uid, required this.email, this.displayName});

  // Identificador permanente del usuario (por él están sus entradas en la base).
  final String uid;

  // Correo. En una cuenta de GitHub puede estar oculto; entonces aquí hay una cadena vacía.
  final String email;

  final String? displayName;

  // Cómo mostrar a la persona en pantalla: nombre, si no correo, si no uid.
  String get label {
    final String? name = displayName;
    if (name != null && name.isNotEmpty) return name;
    if (email.isNotEmpty) return email;
    return uid;
  }

  @override
  bool operator ==(Object other) =>
      other is AppUser &&
      other.uid == uid &&
      other.email == email &&
      other.displayName == displayName;

  @override
  int get hashCode => Object.hash(uid, email, displayName);

  @override
  String toString() => 'AppUser($uid, $email)';
}
