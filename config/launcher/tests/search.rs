use workstation_launcher::{Application, search};

fn ids<'a>(apps: &[&'a Application]) -> Vec<&'a str> {
    apps.iter().map(|app| app.id()).collect()
}

#[test]
fn exact_prefix_word_prefix_and_substring_are_ranked_in_that_order() {
    let apps = [
        Application::new("substring", "Bonfire"),
        Application::new("word", "A Fire"),
        Application::new("prefix", "Firefox"),
        Application::new("exact", "Fire"),
    ];
    assert_eq!(
        ids(&search(&apps, "fire")),
        ["exact", "prefix", "word", "substring"]
    );
}

#[test]
fn every_query_word_must_match_even_in_reverse_order() {
    let apps = [
        Application::new("studio-only", "Studio"),
        Application::new("code-only", "Code Editor"),
        Application::new("both", "Visual Studio Code"),
    ];
    assert_eq!(ids(&search(&apps, "cod stud")), ["both"]);
    assert!(search(&apps, "studio audio").is_empty());
}

#[test]
fn search_normalizes_case_and_whitespace_but_keeps_display_text() {
    let apps = [Application::new("notes", "Éditeur\u{a0}  de Notes")];
    let matches = search(&apps, " \tÉDITEUR de\nnotes ");
    assert_eq!(ids(&matches), ["notes"]);
    assert_eq!(matches[0].name(), "Éditeur\u{a0}  de Notes");
}

#[test]
fn duplicate_display_names_keep_distinct_launch_ids_and_deterministic_order() {
    let apps = [
        Application::new("org.example.second", "Editor"),
        Application::new("org.example.first", "Editor"),
    ];
    assert_eq!(
        ids(&search(&apps, "editor")),
        ["org.example.first", "org.example.second"]
    );
}

#[test]
fn empty_query_lists_applications_in_name_order() {
    let apps = [Application::new("z", "Zulu"), Application::new("a", "alpha")];
    assert_eq!(ids(&search(&apps, " \t")), ["a", "z"]);
    assert!(search(&[], "editor").is_empty());
}

#[test]
fn only_the_display_name_is_searchable() {
    let apps = [Application::new("org.example.editor", "Notes")];
    assert!(search(&apps, "editor").is_empty());
}
