class Trilha {
  final int id;
  final String titulo;
  final String tipo;
  final String imagem;
  final int pontos_necessarios;
  final int pontos;
  final double pos_x;
  final double pos_y;

  Trilha({
    required this.id,
    required this.titulo,
    required this.tipo,
    required this.imagem,
    required this.pontos_necessarios,
    required this.pontos,
    required this.pos_x,
    required this.pos_y,
  });

  // Este método transforma o mapa que vem do JSON em um objeto Trilha
factory Trilha.fromJson(Map<String, dynamic> json) {
    return Trilha(
      // Se vier "0" (String) ou 0 (int), transforma em int de forma segura
      id: json['id'] != null ? int.parse(json['id'].toString()) : 0,
      
      titulo: json['titulo'] ?? '',
      tipo: json['tipo'] ?? '',
      imagem: json['imagem'] ?? '',
      
      // Correção crucial: aplicando o parse também aqui caso venha como String
      pontos_necessarios: json['pontos_necessarios'] != null 
          ? int.parse(json['pontos_necessarios'].toString()) 
          : 0,
          
      pontos: json['pontos'] != null 
          ? int.parse(json['pontos'].toString()) 
          : 0,
      
      // Converte para double com segurança, mesmo se o JSON trouxer "0.75" em texto
      pos_x: json['pos_x'] != null 
          ? double.parse(json['pos_x'].toString()) 
          : 0.0, 
          
      pos_y: json['pos_y'] != null 
          ? double.parse(json['pos_y'].toString()) 
          : 0.0,
    );
  }
}