use std::env;
use std::process::ExitCode;

use rhai::packages::Package;
use rhai::{Engine, EvalAltResult};
use rhai_rand::RandomPackage;

const SCRIPTS: [&str; 3] = ["cell.rhai", "world.rhai", "play.rhai"];

fn main() -> ExitCode {
    let mut engine = Engine::new();
    engine.register_global_module(RandomPackage::new().as_shared_module());
    engine.register_fn("env", |name: &str| env::var(name).unwrap_or_default());

    if env::args().nth(1).as_deref() == Some("--check") {
        for script in SCRIPTS {
            if let Err(err) = engine.compile_file(script.into()) {
                return fail(script, &err);
            }
        }
        return ExitCode::SUCCESS;
    }

    match engine.run_file("play.rhai".into()) {
        Ok(()) => ExitCode::SUCCESS,
        Err(err) => fail("play.rhai", &err),
    }
}

fn fail(script: &str, err: &EvalAltResult) -> ExitCode {
    eprintln!("{script}: {err}");
    ExitCode::FAILURE
}
