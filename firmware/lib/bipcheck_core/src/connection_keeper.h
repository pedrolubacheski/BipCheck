// Decide quando aquecer a conexão HTTPS, para o aluno não esperar o TLS (lento no ESP32)
#pragma once

#include <cstdint>

namespace bipcheck {

enum class WarmUp {
  None,
  NewConnection,  // o Wi-Fi acabou de conectar (ou voltou): a conexão antiga não serve mais
  KeepAlive,      // o leitor está parado: o servidor fecharia a conexão ociosa
};

class ConnectionKeeper {
 public:
  explicit ConnectionKeeper(uint32_t idleMs) : idleMs_(idleMs) {}

  // Chamar enquanto não há cartão para enviar
  WarmUp next(bool wifiConnected, uint32_t nowMs);

  // Chamar depois de cada requisição. answered = o servidor respondeu (qualquer código HTTP)
  void onRequest(bool answered, uint32_t nowMs);

 private:
  uint32_t idleMs_;
  uint32_t lastRequestAtMs_ = 0;
  bool needsNewConnection_ = true;
};

}  // namespace bipcheck
