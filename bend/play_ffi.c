Term play_monotonic_time_run(Env e, Term* f, IoWork* w) {
  return (Term)(io_tick() / 1000);
}

static void __attribute__((constructor)) play_monotonic_time_use(void) {
  io_eff(CID(monotonic_time), play_monotonic_time_run);
}
