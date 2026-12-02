# Voice and SMS worker

A Cloudflare Worker that receives telephony webhooks (voice and SMS), verifies the provider signature,
and runs a small tool-using agent that answers by voice, text or email. Voice replies are generated with a
text-to-speech provider; long-running work runs after the webhook response so the provider does not time out.
Sample data, phone numbers and prompts were removed from this snapshot.
