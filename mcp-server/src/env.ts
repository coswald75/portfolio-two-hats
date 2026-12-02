import type { OAuthHelpers } from "@cloudflare/workers-oauth-provider";
import type { CallAnnouncementEnv } from "@team-app/shared/call-announcement";
import type { IdentityEnv, Props } from "@team-app/shared/identity";
import type { MockStore } from "@team-app/shared/mock-store";
import type { TeamAppMCP } from "./index";

export type { Props };

export interface Env extends IdentityEnv, CallAnnouncementEnv {
  MCP_OBJECT: DurableObjectNamespace<TeamAppMCP>;
  MOCK_STORE: DurableObjectNamespace<MockStore>;
  OAUTH_PROVIDER: OAuthHelpers;
  /** This Worker's public origin, e.g. https://mcp.example.com. */
  PUBLIC_URL: string;
  /** Comma-separated origins allowed to receive tokens. */
  ALLOWED_REDIRECT_ORIGINS: string;
  /** "open" signs straight in as the demo leader, no passcode. Only honored on mock data. */
  AUTH_MODE?: string;
}
