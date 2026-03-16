use serde::Deserialize;

#[derive(Debug, Deserialize)]
pub struct Config {
    pub port: u16,
    pub database_url: String,
    pub rpc_url_sepolia: String,
}

impl Config {
    pub fn from_env() -> Self {
        dotenvy::dotenv().ok();
        
        let port = std::env::var("PORT")
            .unwrap_or_else(|_| "8080".to_string())
            .parse()
            .expect("PORT must be a number");
            
        let database_url = std::env::var("DATABASE_URL")
            .expect("DATABASE_URL must be set");
            
        let rpc_url_sepolia = std::env::var("RPC_URL_SEPOLIA")
            .unwrap_or_else(|_| "https://ethereum-sepolia.publicnode.com".to_string());

        Self {
            port,
            database_url,
            rpc_url_sepolia,
        }
    }
}
