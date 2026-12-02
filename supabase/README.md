# Database

Schema, row-level security (RLS) policies, realtime and a private storage bucket, in a dedicated Postgres schema
of a shared Supabase project. Seed data was removed from this snapshot.

Tests run the migrations in PGlite (Postgres in WASM) with small stand-ins for Supabase's `auth` and `storage`
schemas, then check the policies as member, leader and anonymous users. No Docker or cloud account is needed.
