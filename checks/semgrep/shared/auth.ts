// Fixtures for auth.yaml: named ESM import of jsonwebtoken.
import { verify } from "jsonwebtoken";

export function check(t: string, k: string) {
  // ruleid: va-jwt-verify-without-algorithms-js
  const a = verify(t, k);
  // ruleid: va-jwt-verify-without-algorithms-js
  const b = verify(t, k, { audience: "api" });
  // ok: va-jwt-verify-without-algorithms-js
  return verify(t, k, { algorithms: ["RS256"], audience: "api" });
}
