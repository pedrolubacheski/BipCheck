#include "connection_keeper.h"

namespace bipcheck {

WarmUp ConnectionKeeper::next(bool wifiConnected, uint32_t nowMs) {
  if (!wifiConnected) {
    needsNewConnection_ = true;
    return WarmUp::None;
  }
  if (needsNewConnection_) {
    // Uma tentativa por reconexão: se ela falhar, a próxima só vem depois do tempo ocioso
    needsNewConnection_ = false;
    return WarmUp::NewConnection;
  }
  return nowMs - lastRequestAtMs_ >= idleMs_ ? WarmUp::KeepAlive : WarmUp::None;
}

void ConnectionKeeper::onRequest(bool answered, uint32_t nowMs) {
  lastRequestAtMs_ = nowMs;
  if (answered) {
    needsNewConnection_ = false;
  }
}

}  // namespace bipcheck
