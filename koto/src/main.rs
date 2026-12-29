use std::error::Error;
use std::process::ExitCode;
use std::{env, fs};

use koto::prelude::*;
use koto::runtime::{self, Ptr};
use mimalloc::MiMalloc;

// The official `koto` command uses the same allocator
#[global_allocator]
static ALLOC: MiMalloc = MiMalloc;

const SCRIPTS: [&str; 3] = ["cell.koto", "world.koto", "play.koto"];

fn main() -> ExitCode {
    let mut koto = Koto::default();
    koto.prelude().insert("random", koto_random::make_module());
    koto.prelude().add_fn("env", |ctx| match ctx.args() {
        [KValue::Str(name)] => Ok(env::var(name.as_str()).unwrap_or_default().into()),
        unexpected => runtime::unexpected_args("|String|", unexpected),
    });

    if env::args().nth(1).as_deref() == Some("--check") {
        for script in SCRIPTS {
            if let Err(err) = compile(&mut koto, script) {
                return fail(script, &*err);
            }
        }
        return ExitCode::SUCCESS;
    }

    match compile(&mut koto, "play.koto").and_then(|chunk| Ok(koto.run(chunk)?)) {
        Ok(_) => ExitCode::SUCCESS,
        Err(err) => fail("play.koto", &*err),
    }
}

fn compile(koto: &mut Koto, script: &str) -> Result<Ptr<Chunk>, Box<dyn Error>> {
    let source = fs::read_to_string(script)?;
    Ok(koto.compile(CompileArgs::new(&source).script_path(script))?)
}

fn fail(script: &str, err: &dyn Error) -> ExitCode {
    eprintln!("{script}: {err}");
    ExitCode::FAILURE
}
