use std::path::PathBuf;
use tauri::api::dialog::FileDialogBuilder;
use tauri::{command, generate_context, generate_handler, Builder};

#[command]
fn get_app_dir() -> PathBuf {
    std::env::current_exe()
        .unwrap()
        .parent()
        .unwrap()
        .join("data")
}

#[command]
async fn pick_folder() -> Option<PathBuf> {
    let (sender, receiver) = std::sync::mpsc::channel();
    FileDialogBuilder::new().pick_folder(move |path| {
        let _ = sender.send(path);
    });
    receiver.recv().unwrap_or(None)
}

#[command]
async fn read_text_file(path: PathBuf) -> Result<String, String> {
    std::fs::read_to_string(&path).map_err(|e| e.to_string())
}

#[command]
async fn write_text_file(path: PathBuf, content: String) -> Result<(), String> {
    if let Some(parent) = path.parent() {
        let _ = std::fs::create_dir_all(parent);
    }
    std::fs::write(&path, content).map_err(|e| e.to_string())
}

fn main() {
    tauri::Builder::default()
        .invoke_handler(tauri::generate_handler![
            get_app_dir,
            pick_folder,
            read_text_file,
            write_text_file
        ])
        .run(tauri::generate_context!())
        .expect("error while running tauri application");
}
