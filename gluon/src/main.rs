use std::env;
use std::process::exit;
use std::sync::LazyLock;
use std::time::Instant;

use gluon::import::add_extern_module;
use gluon::vm::{self, ExternModule, api::IO, primitive, record};
use gluon::{Thread, ThreadExt, new_vm};

static START: LazyLock<Instant> = LazyLock::new(Instant::now);

fn monotonic_ns(_: ()) -> IO<i64> {
    IO::Value(START.elapsed().as_nanos() as i64)
}

fn load_clock(vm: &Thread) -> vm::Result<ExternModule> {
    ExternModule::new(vm, record! { monotonic_ns => primitive!(1, monotonic_ns) })
}

fn main() {
    let check_only = env::args().any(|arg| arg == "--check");

    let vm = new_vm();
    vm.get_database_mut().run_io(!check_only);
    add_extern_module(&vm, "clock", load_clock);

    if let Err(error) = vm.load_file("play.glu") {
        eprintln!("{error}");
        exit(1);
    }
}
