const keyFor = (owner) => `hemes_local_vault_${owner}`;

export function loadChats(owner) {
  try {
    return JSON.parse(localStorage.getItem(keyFor(owner)) || '{}');
  } catch {
    return {};
  }
}

export function saveMessageLocally(owner, peer, messageObj) {
  const vault = loadChats(owner);
  if (!vault[peer]) vault[peer] = [];
  vault[peer].push(messageObj);
  localStorage.setItem(keyFor(owner), JSON.stringify(vault));
  return vault;
}
