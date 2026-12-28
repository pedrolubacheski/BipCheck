// zod/mini em vez do zod completo: mesma validação, sem carregar a biblioteca inteira na tela de Alunos
import { z } from 'zod/mini';

// Aceita o UID como as pessoas costumam digitar ("a1 b2:c3-d4") e devolve "A1B2C3D4"
const cardUidSchema = z.pipe(
  z.pipe(
    z.string(),
    z.transform((value: string) => value.replace(/[\s:-]/g, '').toUpperCase()),
  ),
  z.string().check(z.regex(/^[0-9A-F]{8,20}$/, 'O UID deve ter de 8 a 20 dígitos hexadecimais.')),
);

export function normalizeCardUid(value: string): string {
  return cardUidSchema.parse(value);
}
