#[derive(Debug)]
pub struct Application {
    id: String,
    name: String,
    search_name: String,
}

impl Application {
    /// `id` is the platform adapter's launch identifier, never the display name.
    pub fn new(id: impl Into<String>, name: impl Into<String>) -> Self {
        let name = name.into();
        let search_name = normalize(&name);
        Self {
            id: id.into(),
            name,
            search_name,
        }
    }

    pub fn id(&self) -> &str {
        &self.id
    }

    pub fn name(&self) -> &str {
        &self.name
    }
}

fn normalize(text: &str) -> String {
    text.split_whitespace()
        .collect::<Vec<_>>()
        .join(" ")
        .to_lowercase()
}

/// Ranks exact names, whole-query prefixes, word prefixes, then substrings.
/// Every query word must match; an empty query lists all applications.
#[must_use]
pub fn search<'a>(applications: &'a [Application], query: &str) -> Vec<&'a Application> {
    let query = normalize(query);
    let terms: Vec<_> = query.split_whitespace().collect();
    let mut matches: Vec<_> = applications
        .iter()
        .filter_map(|app| {
            let name = &app.search_name;
            let rank = if query.is_empty() || name == &query {
                0
            } else if name.starts_with(&query) {
                1
            } else if terms
                .iter()
                .all(|term| name.split_whitespace().any(|word| word.starts_with(term)))
            {
                2
            } else if terms.iter().all(|term| name.contains(term)) {
                3
            } else {
                return None;
            };
            Some((rank, app))
        })
        .collect();
    matches.sort_unstable_by_key(|&(rank, app)| (rank, &app.search_name, &app.id));
    matches.into_iter().map(|(_, app)| app).collect()
}
