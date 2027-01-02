///|
struct Loader {
  home : StringView
  cwd : StringView
  models : Array[Model]
  providers : Map[String, ProviderConfig]
  resource_reader : (async (StringView) -> String?)?
}

///|
const CODEX_DEFAULT_SELECTOR = "codex/gpt-5.6-sol"

///|
/// Create a model loader scoped to the given MoonSuite root and
/// current working directory.
///
/// Parameters:
///
/// - home: Absolute path to the MoonSuite root.
/// - cwd: Absolute path to the current project directory.
///
/// Returns a Loader instance with an empty model cache that can be
/// populated by calling `load`.
///
/// Populate the loader's in-memory model cache by reading project and user
/// model configuration files from the MoonSuite MoonClaw product home.
pub async fn Loader::new(
  home? : StringView,
  cwd? : StringView,
  resource_reader? : async (StringView) -> String?,
) -> Loader {
  let home = match home {
    Some(home) => home
    None => @os.home()
  }
  let cwd = match cwd {
    Some(cwd) => cwd
    None => @os.cwd()
  }
  let loader = Loader::{
    home,
    cwd,
    models: [],
    providers: Map([]),
    resource_reader,
  }
  loader.load()
  loader
}

///|
fn moonclaw_root_config_path(root : StringView) -> String {
  @moonsuite.product_artifact_for_workspace_root(
    root.to_owned(),
    "moonclaw",
    "moonclaw.json",
  )
}

///|
fn moonclaw_root_models_path(root : StringView) -> String {
  @moonsuite.product_artifact_for_workspace_root(
    root.to_owned(),
    "moonclaw",
    @pathx.join("models", "models.json"),
  )
}

///|
fn moonclaw_root_providers_path(root : StringView) -> String {
  @moonsuite.product_artifact_for_workspace_root(
    root.to_owned(),
    "moonclaw",
    "providers.json",
  )
}

///|
fn moonclaw_config_paths(root : StringView) -> Array[String] {
  [moonclaw_root_config_path(root)]
}

///|
fn moonclaw_models_paths(root : StringView) -> Array[String] {
  [moonclaw_root_models_path(root), moonclaw_root_providers_path(root)]
}

///|
fn merge_providers(
  into : Map[String, ProviderConfig],
  providers : Map[String, ProviderConfig],
) -> Unit {
  for name, config in providers {
    into.set(name, config)
  }
}

///|
async fn Loader::load(self : Loader) -> Unit {
  self.models.clear()
  self.providers.clear()

  async fn load_from_path(path : StringView) -> Array[Model] {
    let text = self.read_config_resource(path).unwrap_or("")
    let json = @json.parse(text) catch { _ => return [] }
    guard json is Array(_) else { return [] }
    @json.from_json(json) catch {
      _ => []
    }
  }

  async fn load_providers_from_path(
    path : StringView,
  ) -> Map[String, ProviderConfig] {
    let text = self.read_config_resource(path).unwrap_or("")
    let json = @json.parse(text) catch { _ => return Map([]) }
    guard json is Object(obj) else { return Map([]) }
    if obj.get("providers") is Some(_) {
      let providers_file : ProvidersFile = @json.from_json(json) catch {
        _ => return Map([])
      }
      providers_file.providers
    } else {
      Map([])
    }
  }

  async fn load_providers_from_moonclaw_config(
    path : StringView,
  ) -> Map[String, ProviderConfig] {
    let text = self.read_config_resource(path).unwrap_or("")
    let json = @json.parse(text) catch { _ => return Map([]) }
    guard json is Object(obj) else { return Map([]) }
    guard obj.get("models") is Some(models_json) else { return Map([]) }
    guard models_json is Object(models_obj) else { return Map([]) }
    guard models_obj.get("providers") is Some(providers_json) else {
      return Map([])
    }
    @json.from_json(providers_json) catch {
      _ => Map([])
    }
  }

  for path in moonclaw_models_paths(self.cwd) {
    if self.resource_reader is Some(_) || @fsx.exists(path) {
      self.models.append(load_from_path(path))
      merge_providers(self.providers, load_providers_from_path(path))
    }
  }
  for path in moonclaw_models_paths(self.home) {
    if self.resource_reader is Some(_) || @fsx.exists(path) {
      self.models.append(load_from_path(path))
      merge_providers(self.providers, load_providers_from_path(path))
    }
  }
  for path in moonclaw_config_paths(self.cwd) {
    if self.resource_reader is Some(_) || @fsx.exists(path) {
      merge_providers(self.providers, load_providers_from_moonclaw_config(path))
    }
  }
  for path in moonclaw_config_paths(self.home) {
    if self.resource_reader is Some(_) || @fsx.exists(path) {
      merge_providers(self.providers, load_providers_from_moonclaw_config(path))
    }
  }
}

///|
async fn Loader::load_moonclaw_api_key(self : Loader) -> String? {
  async fn load_from_path(path : String) -> String? {
    if self.resource_reader is None && !@fsx.exists(path) {
      return None
    }
    let text = self.read_config_resource(path).unwrap_or("")
    let json = @json.parse(text) catch { _ => return None }
    guard json is Object(obj) else { return None }
    if obj.get("api_key") is Some(api_key_json) {
      guard api_key_json is String(api_key) else { return None }
      return Some(api_key)
    }
    if obj.get("env") is Some(env_json) {
      guard env_json is Object(env) else { return None }
      if env.get("OPEN_ROUTER_API_KEY") is Some(api_key_json) {
        guard api_key_json is String(api_key) else { return None }
        return Some(api_key)
      }
      if env.get("OPENROUTER_API_KEY") is Some(api_key_json) {
        guard api_key_json is String(api_key) else { return None }
        return Some(api_key)
      }
      if env.get("QWEN_API_KEY") is Some(api_key_json) {
        guard api_key_json is String(api_key) else { return None }
        return Some(api_key)
      }
    }
    None
  }
  for path in moonclaw_config_paths(self.cwd) {
    if load_from_path(path) is Some(api_key) {
      logger.info("Loaded API key from project MoonClaw config")
      return Some(api_key)
    }
  }
  for path in moonclaw_config_paths(self.home) {
    if load_from_path(path) is Some(api_key) {
      logger.info("Loaded API key from user MoonClaw config")
      return Some(api_key)
    }
  }
  None
}

///|
async fn Loader::load_qwen_api_key(self : Loader) -> String? {
  async fn load_from_path(path : String) -> String? {
    if self.resource_reader is None && !@fsx.exists(path) {
      return None
    }
    let text = self.read_config_resource(path).unwrap_or("")
    let json = @json.parse(text) catch { _ => return None }
    guard json is Object(obj) else { return None }
    if obj.get("qwen_api_key") is Some(api_key_json) {
      guard api_key_json is String(api_key) else { return None }
      return Some(api_key)
    }
    if obj.get("env") is Some(env_json) {
      guard env_json is Object(env) else { return None }
      if env.get("QWEN_API_KEY") is Some(api_key_json) {
        guard api_key_json is String(api_key) else { return None }
        return Some(api_key)
      }
      if env.get("DASHSCOPE_API_KEY") is Some(api_key_json) {
        guard api_key_json is String(api_key) else { return None }
        return Some(api_key)
      }
    }
    None
  }
  for path in moonclaw_config_paths(self.cwd) {
    if load_from_path(path) is Some(api_key) {
      logger.info("Loaded Qwen API key from project MoonClaw config")
      return Some(api_key)
    }
  }
  for path in moonclaw_config_paths(self.home) {
    if load_from_path(path) is Some(api_key) {
      logger.info("Loaded Qwen API key from user MoonClaw config")
      return Some(api_key)
    }
  }
  if @os.getenv("QWEN_API_KEY") is Some(api_key) {
    return Some(api_key)
  }
  if @os.getenv("DASHSCOPE_API_KEY") is Some(api_key) {
    return Some(api_key)
  }
  None
}

///|
async fn Loader::load_kimi_api_key(self : Loader) -> String? {
  async fn load_from_path(path : String) -> String? {
    if self.resource_reader is None && !@fsx.exists(path) {
      return None
    }
    let text = self.read_config_resource(path).unwrap_or("")
    let json = @json.parse(text) catch { _ => return None }
    guard json is Object(obj) else { return None }
    if obj.get("kimi_api_key") is Some(api_key_json) {
      guard api_key_json is String(api_key) else { return None }
      return Some(api_key)
    }
    if obj.get("env") is Some(env_json) {
      guard env_json is Object(env) else { return None }
      if env.get("KIMI_API_KEY") is Some(api_key_json) {
        guard api_key_json is String(api_key) else { return None }
        return Some(api_key)
      }
      if env.get("MOONSHOT_API_KEY") is Some(api_key_json) {
        guard api_key_json is String(api_key) else { return None }
        return Some(api_key)
      }
    }
    None
  }
  for path in moonclaw_config_paths(self.cwd) {
    if load_from_path(path) is Some(api_key) {
      logger.info("Loaded Kimi API key from project MoonClaw config")
      return Some(api_key)
    }
  }
  for path in moonclaw_config_paths(self.home) {
    if load_from_path(path) is Some(api_key) {
      logger.info("Loaded Kimi API key from user MoonClaw config")
      return Some(api_key)
    }
  }
  if @os.getenv("KIMI_API_KEY") is Some(api_key) {
    return Some(api_key)
  }
  if @os.getenv("MOONSHOT_API_KEY") is Some(api_key) {
    return Some(api_key)
  }
  None
}

///|
async fn Loader::load_kimi_coding_api_key(self : Loader) -> String? {
  async fn load_from_path(path : String) -> String? {
    if self.resource_reader is None && !@fsx.exists(path) {
      return None
    }
    let text = self.read_config_resource(path).unwrap_or("")
    let json = @json.parse(text) catch { _ => return None }
    guard json is Object(obj) else { return None }
    if obj.get("kimi_coding_api_key") is Some(api_key_json) {
      guard api_key_json is String(api_key) else { return None }
      return Some(api_key)
    }
    if obj.get("env") is Some(env_json) {
      guard env_json is Object(env) else { return None }
      if env.get("KIMI_CODING_API_KEY") is Some(api_key_json) {
        guard api_key_json is String(api_key) else { return None }
        return Some(api_key)
      }
    }
    None
  }
  for path in moonclaw_config_paths(self.cwd) {
    if load_from_path(path) is Some(api_key) {
      logger.info("Loaded Kimi Coding API key from project MoonClaw config")
      return Some(api_key)
    }
  }
  for path in moonclaw_config_paths(self.home) {
    if load_from_path(path) is Some(api_key) {
      logger.info("Loaded Kimi Coding API key from user MoonClaw config")
      return Some(api_key)
    }
  }
  if @os.getenv("KIMI_CODING_API_KEY") is Some(api_key) {
    return Some(api_key)
  }
  None
}

///|
fn split_provider_model_selector(name : String) -> (String?, String) {
  if name.contains("/") {
    let parts = name.split("/").to_array()
    let provider_name = parts.get(0).unwrap_or("").to_owned()
    let id = parts[1:].join("/")
    (Some(provider_name), id)
  } else {
    (None, name)
  }
}

///|
async fn Loader::load_from_providers(self : Loader, name : String) -> Model? {
  let (target_provider, model_id) = split_provider_model_selector(name)
  for provider_name, config in self.providers {
    if target_provider is Some(target) && provider_name != target {
      continue
    }
    for model_config in config.models {
      if model_config.id == model_id {
        let api_key = match config.apiKey {
          Some(key) => key
          None => return None
        }
        let base_url = match config.baseUrl {
          Some(url) => url
          None => return None
        }
        let safe_zone_tokens = match model_config.contextWindow {
          Some(window) => window
          None => 128_000
        }
        let model_type = match config.api {
          Some("anthropic-messages") => SaaS(Anthropic)
          Some("openai") => SaaS(OpenAI)
          Some("openai-completions") => SaaS(OpenAI)
          _ => SaaS(OpenAI)
        }
        logger.info(
          "Loaded model '\{model_id}' from provider '\{provider_name}'",
        )
        let qualified_name = "\{provider_name}/\{model_id}"
        let model = Model::new(
          api_key~,
          base_url~,
          name=qualified_name,
          model_name=model_config.id,
          model_type~,
          safe_zone_tokens~,
          input_modalities=model_config.input.unwrap_or(["text"]),
        )
        return Some(model)
      }
    }
  }
  None
}

///|
async fn Loader::load_first_provider_model(self : Loader) -> Model? {
  for provider_name, config in self.providers {
    let api_key = match config.apiKey {
      Some(key) => key
      None => continue
    }
    let base_url = match config.baseUrl {
      Some(url) => url
      None => continue
    }
    if config.models.get(0) is Some(model_config) {
      let safe_zone_tokens = match model_config.contextWindow {
        Some(window) => window
        None => 128_000
      }
      let model_type = match config.api {
        Some("anthropic-messages") => SaaS(Anthropic)
        Some("openai") => SaaS(OpenAI)
        _ => SaaS(OpenAI)
      }
      logger.info(
        "Auto-detected model '\{model_config.id}' from provider '\{provider_name}'",
      )
      let qualified_name = "\{provider_name}/\{model_config.id}"
      let model = Model::new(
        api_key~,
        base_url~,
        name=qualified_name,
        model_name=model_config.id,
        model_type~,
        safe_zone_tokens~,
        input_modalities=model_config.input.unwrap_or(["text"]),
      )
      return Some(model)
    }
  }
  None
}

///|
fn model_from_moongate_catalog(
  base_url : String,
  catalog_model : @moongate.MoonGateModel,
) -> Model {
  let model_name = catalog_model.id()
  Model::new(
    api_key="",
    base_url~,
    name="moongate/\{model_name}",
    model_name~,
    model_type=SaaS(OpenAI),
    safe_zone_tokens=catalog_model.context_window().unwrap_or(128_000),
    description="Routed through the active MoonGate service",
    input_modalities=catalog_model.input_modalities(),
    text_only=catalog_model.text_only(),
    acp_tools=catalog_model.acp_tools(),
  )
}

///|
async fn Loader::load_moongate_model(self : Loader, name : String) -> Model? {
  guard name.strip_prefix("moongate/") is Some(requested) else { return None }
  guard !requested.is_empty() && requested == requested.trim() else {
    return None
  }
  let mut discovered = @moongate.discover_from_suite_status_for_workspace_root(
    self.cwd.to_owned(),
  )
  // When running outside a MoonBook/suite workspace (e.g. standalone repo CLI),
  // check the user's home and macOS MoonGate desktop suite-status locations.
  // Never fall back to providers.json or models.json for reserved `moongate/*`.
  if discovered is None && self.home != self.cwd {
    discovered = @moongate.discover_from_suite_status_for_workspace_root(
      self.home.to_owned(),
    )
    if discovered is None {
      let desktop_suite = @pathx.join(
        self.home,
        "Library/Application Support/dev.vectie.moongate",
      )
      discovered = @moongate.discover_from_suite_status_for_workspace_root(
        desktop_suite,
      )
    }
  }
  guard discovered is Some(client) else {
    logger.warn(
      "MoonGate suite status unavailable for model lookup from '\{self.cwd}'",
    )
    return None
  }
  let catalog = match client.model_catalog() {
    Ok(catalog) => catalog
    Err(error) => {
      logger.warn(
        "MoonGate live model catalog unavailable at '\{client.base_url()}': \{error}; refusing stale suite-status model selection",
      )
      []
    }
  }
  let model = select_moongate_catalog_model(name, client.base_url(), catalog)
  if model is Some(value) {
    logger.info(
      "Loaded model '\{value.model_name}' from active MoonGate catalog",
    )
  }
  model
}

///|
fn select_moongate_catalog_model(
  selector : String,
  base_url : String,
  catalog : Array[@moongate.MoonGateModel],
) -> Model? {
  guard selector.strip_prefix("moongate/") is Some(requested) &&
    !requested.is_empty() &&
    requested == requested.trim() else {
    return None
  }
  for catalog_model in catalog {
    if catalog_model.id() == requested.to_owned() {
      return Some(
        model_from_moongate_catalog(base_url + "/openclaw/v1", catalog_model),
      )
    }
  }
  None
}

///|
/// Reserved selectors never reach provider manifests, cached models or fallback.
/// The resolver boundary permits deterministic tests without service startup.
async fn resolve_model_route(
  name : String?,
  moongate~ : async (String) -> Model?,
  legacy~ : async (String?) -> Model?,
) -> Model? {
  if name is Some(selector) && selector.trim().has_prefix("moongate/") {
    return moongate(selector)
  }
  legacy(name)
}

///|
/// Resolve `moongate/<catalog-id>` exclusively through the active MoonGate
/// live catalog. Other selectors retain configured/provider lookup and legacy
/// fallback; omitting the selector retains existing automatic selection.
/// Returns `None` when the requested route is unavailable.
pub async fn Loader::get_model(self : Loader, name? : String) -> Model? {
  resolve_model_route(
    name,
    moongate=selector => self.load_moongate_model(selector),
    legacy=selector => self.get_legacy_model(name?=selector),
  )
}

///|
async fn Loader::get_legacy_model(self : Loader, name? : String) -> Model? {
  self.load()
  if name is Some(model_name) {
    let trimmed = model_name.trim()
    if trimmed == "codex" || trimmed.has_prefix("codex/") {
      return self.load_codex_model(model_name, allow_auto_login=true)
    }
  }
  if name is Some(model_name) {
    if self.load_from_providers(model_name) is Some(model) {
      return Some(model)
    }
  }
  let configured_model = if name is Some(name) {
    for model in self.models {
      if model.name == name {
        logger.info("Loaded model '\{name}' from configuration")
        break Some(model)
      }
    } nobreak {
      None
    }
  } else {
    self.models.get(0)
  }
  if configured_model is Some(model) {
    return Some(model)
  }
  if name is Some(model_name) && model_name.has_prefix("copilot/") {
    return self.load_copilot_model(model_name, allow_auto_login=true)
  }
  if name is Some(model_name) && model_name.has_prefix("qwen/") {
    return self.load_qwen_model(model_name)
  }
  if name is Some(model_name) && model_name.has_prefix("kimi/") {
    return self.load_kimi_model(model_name)
  }
  if name is Some(model_name) && model_name.has_prefix("kimi-coding/") {
    return self.load_kimi_coding_model(model_name)
  }
  if name is Some(model_name) {
    return self.load_openrouter_model(Some(model_name))
  }
  logger.info("No model specified, auto-detecting...")
  if self.load_first_provider_model() is Some(model) {
    return Some(model)
  }
  if self.load_qwen_model("qwen/qwen3-coder-plus") is Some(model) {
    return Some(model)
  }
  if self.load_kimi_model("kimi/kimi-k2.5") is Some(model) {
    return Some(model)
  }
  if self.load_kimi_coding_model("kimi-coding/k2p5") is Some(model) {
    return Some(model)
  }
  if self.load_openrouter_model(None) is Some(model) {
    return Some(model)
  }
  if self.load_codex_model(CODEX_DEFAULT_SELECTOR, allow_auto_login=false)
    is Some(model) {
    return Some(model)
  }
  if self.load_copilot_model(
      "copilot/claude-sonnet-4.5",
      allow_auto_login=false,
    )
    is Some(model) {
    return Some(model)
  }
  logger.error(
    "No API key found. Set QWEN_API_KEY/KIMI_API_KEY/KIMI_CODING_API_KEY/OPENROUTER_API_KEY/OPENAI_API_KEY environment variable or use a codex/ or copilot/ model to authenticate via OAuth.",
  )
  None
}

///|
async fn Loader::load_openrouter_model(self : Loader, name : String?) -> Model? {
  let api_key = if self.load_moonclaw_api_key() is Some(api_key) {
    Some(api_key)
  } else if @os.getenv("OPENROUTER_API_KEY") is Some(api_key) {
    Some(api_key)
  } else if @os.getenv("OPENAI_API_KEY") is Some(api_key) {
    Some(api_key)
  } else {
    None
  }
  guard api_key is Some(api_key) else { return None }
  let base_url = "https://openrouter.ai/api/v1"
  let (model_name, safe_zone_tokens, supports_anthropic_prompt_caching) = match
    name {
    Some("qwen/qwen3-coder-plus") => ("qwen/qwen3-coder-plus", 128_000, false)
    Some("qwen/qwen3-coder-flash") => ("qwen/qwen3-coder-flash", 128_000, false)
    Some("x-ai/grok-4-fast") => ("x-ai/grok-4-fast", 2_000_000, false)
    Some("x-ai/grok-code-fast-1") => ("x-ai/grok-code-fast-1", 256_000, false)
    Some("anthropic/claude-haiku-4.5") =>
      ("anthropic/claude-haiku-4.5", 200_000, true)
    Some("anthropic/claude-sonnet-4.5") =>
      ("anthropic/claude-sonnet-4.5", 200_000, true)
    Some("anthropic/claude-opus-4.5") =>
      ("anthropic/claude-opus-4.5", 200_000, true)
    Some("openai/gpt-5-codex") => ("openai/gpt-5-codex", 400_000, false)
    Some("openai/gpt-5") => ("openai/gpt-5", 400_000, false)
    Some("openai/gpt-5-mini") => ("openai/gpt-5-mini", 400_000, false)
    Some("openai/gpt-5-nano") => ("openai/gpt-5-nano", 400_000, false)
    Some("moonshotai/kimi-k2-0905") =>
      ("moonshotai/kimi-k2-0905", 262_144, false)
    Some("z-ai/glm-4.6") => ("z-ai/glm-4.6", 202_752, false)
    Some("minimax/minimax-m2") => ("minimax/minimax-m2", 204_800, false)
    Some("deepseek/deepseek-v3.2") => ("deepseek/deepseek-v3.2", 200_000, false)
    None => ("anthropic/claude-sonnet-4.5", 200_000, true)
    Some(other) => (other, 128_000, false)
  }
  logger.info("Using OpenRouter model '\{model_name}'")
  let model = Model::new(
    api_key~,
    base_url~,
    name=model_name,
    safe_zone_tokens~,
    supports_anthropic_prompt_caching~,
  )
  Some(model)
}

///|
fn codex_model_from_selector(name : String) -> CodexModels? {
  match name {
    "codex/gpt-5.6-sol" => Some(Gpt5_6Sol)
    "codex/gpt-5.4" => Some(Gpt5_4)
    "codex/gpt-5.3-codex" => Some(Gpt5_3Codex)
    _ => None
  }
}

///|
async fn resolve_codex_credentials(
  workspace_root : String,
  global_root_for_test? : String,
) -> @codex.Credentials? {
  if @codex.credentials_exist_for_workspace_root(root=workspace_root) {
    return Some(@codex.load_credentials_for_workspace_root(root=workspace_root))
  }
  let global_credentials_exist = match global_root_for_test {
    Some(root) => @codex.credentials_exist_for_workspace_root(root~)
    None => @codex.credentials_exist()
  }
  if !global_credentials_exist {
    return None
  }
  Some(
    match global_root_for_test {
      Some(root) => @codex.load_credentials_for_workspace_root(root~)
      None => @codex.load_credentials()
    },
  )
}

///|
async fn resolve_copilot_credentials(
  workspace_root : String,
  global_root_for_test? : String,
) -> @copilot.Credentials? {
  if @copilot.credentials_exist_for_workspace_root(root=workspace_root) {
    return Some(
      @copilot.get_valid_credentials_for_workspace_root(root=workspace_root),
    )
  }
  let global_credentials_exist = match global_root_for_test {
    Some(root) => @copilot.credentials_exist_for_workspace_root(root~)
    None => @copilot.credentials_exist()
  }
  if !global_credentials_exist {
    return None
  }
  Some(
    match global_root_for_test {
      Some(root) => @copilot.get_valid_credentials_for_workspace_root(root~)
      None => @copilot.get_valid_credentials()
    },
  )
}

///|
async fn Loader::start_codex_login(self : Loader) -> @codex.Credentials? {
  logger.info("Codex OAuth credentials not found, starting login...")
  Some(@codex.start_oauth_flow_for_workspace_root(root=self.home.to_owned())) catch {
    err => {
      logger.error("OAuth login failed: \{err}")
      None
    }
  }
}

///|
async fn Loader::load_codex_model(
  self : Loader,
  name : String,
  allow_auto_login~ : Bool,
) -> Model? {
  guard codex_model_from_selector(name) is Some(codex_model) else {
    logger.error("Unsupported Codex model selector '\{name}'")
    return None
  }
  let credentials = resolve_codex_credentials(self.home.to_owned()) catch {
    err => {
      logger.error("Failed to load Codex OAuth credentials: \{err}")
      return None
    }
  }
  let credentials = match credentials {
    Some(credentials) => credentials
    None if allow_auto_login => {
      guard self.start_codex_login() is Some(credentials) else { return None }
      credentials
    }
    None => return None
  }
  logger.info("Using Codex OAuth model '\{codex_model}'")
  let model = codex_oauth_model(
    access_token=credentials.accessToken,
    account_id=credentials.accountId,
    refresh_token=credentials.refreshToken,
    id_token=credentials.idToken,
    name=codex_model,
  )
  Some(model)
}

///|
async fn Loader::load_copilot_model(
  self : Loader,
  name : String,
  allow_auto_login~ : Bool,
) -> Model? {
  let credentials = resolve_copilot_credentials(self.home.to_owned()) catch {
    err => {
      logger.error("Failed to load Copilot OAuth credentials: \{err}")
      return None
    }
  }
  let credentials = match credentials {
    Some(credentials) => credentials
    None if allow_auto_login => {
      logger.info("Copilot credentials not found, starting login...")
      @copilot.start_oauth_flow_for_workspace_root(root=self.home.to_owned()) catch {
        err => {
          logger.error("Copilot OAuth login failed: \{err}")
          return None
        }
      }
    }
    None => return None
  }
  let selected_model : CopilotModels = match name {
    // OpenAI models
    "copilot/gpt-4.1" => Gpt4_1
    "copilot/gpt-4o" => Gpt4o
    "copilot/gpt-5" => Gpt5
    "copilot/gpt-5-mini" => Gpt5Mini
    "copilot/gpt-5-codex" => Gpt5Codex
    "copilot/gpt-5.1" => Gpt5_1
    "copilot/gpt-5.1-codex" => Gpt5_1Codex
    "copilot/gpt-5.1-codex-max" => Gpt5_1CodexMax
    "copilot/gpt-5.1-codex-mini" => Gpt5_1CodexMini
    "copilot/gpt-5.2" => Gpt5_2
    "copilot/o3" => O3
    "copilot/o3-mini" => O3Mini
    "copilot/o4-mini" => O4Mini
    // Anthropic models
    "copilot/claude-3.5-sonnet" => Claude3_5Sonnet
    "copilot/claude-3.7-sonnet" => Claude3_7Sonnet
    "copilot/claude-3.7-sonnet-thought" => Claude3_7SonnetThought
    "copilot/claude-haiku-4.5" => ClaudeHaiku4_5
    "copilot/claude-opus-4" => ClaudeOpus4
    "copilot/claude-opus-4.5" => ClaudeOpus4_5
    "copilot/claude-opus-41" => ClaudeOpus41
    "copilot/claude-sonnet-4" => ClaudeSonnet4
    "copilot/claude-sonnet-4.5" => ClaudeSonnet4_5
    // Google models
    "copilot/gemini-2.0-flash-001" => Gemini2_0Flash
    "copilot/gemini-2.5-pro" => Gemini2_5Pro
    "copilot/gemini-3-flash-preview" => Gemini3FlashPreview
    "copilot/gemini-3-pro-preview" => Gemini3ProPreview
    // xAI models
    "copilot/grok-code-fast-1" => GrokCodeFast1
    _ => {
      logger.warn("Unknown Copilot model '\{name}', using gpt-4.1")
      Gpt4_1
    }
  }
  logger.info("Using Copilot model '\{selected_model}'")
  let model = copilot_model(
    copilot_token=credentials.copilot_token,
    github_token=credentials.github_token,
    name=selected_model,
  )
  Some(model)
}

///|
async fn Loader::load_qwen_model(self : Loader, name : String) -> Model? {
  let api_key = self.load_qwen_api_key()
  guard api_key is Some(api_key) else { return None }
  let base_url = "https://dashscope.aliyuncs.com/compatible-mode/v1"
  let (model_name, safe_zone_tokens) = match name {
    "qwen/qwen3-coder-plus" => ("qwen3-coder-plus", 128_000)
    "qwen/qwen3-coder-flash" => ("qwen3-coder-flash", 128_000)
    "qwen/qwen3-235b-a22b" => ("qwen3-235b-a22b", 128_000)
    "qwen/qwen3-32b" => ("qwen3-32b", 128_000)
    "qwen/qwen-max" => ("qwen-max", 32_000)
    "qwen/qwen-plus" => ("qwen-plus", 128_000)
    "qwen/qwen-turbo" => ("qwen-turbo", 128_000)
    "qwen/qwen-long" => ("qwen-long", 1_000_000)
    _ => {
      let model_name = name.strip_prefix("qwen/").unwrap_or(name).to_owned()
      (model_name, 128_000)
    }
  }
  logger.info("Using Qwen model '\{model_name}'")
  let model = Model::new(
    api_key~,
    base_url~,
    name=model_name,
    model_name~,
    model_type=SaaS(Qwen),
    safe_zone_tokens~,
  )
  Some(model)
}

///|
async fn Loader::load_kimi_model(self : Loader, name : String) -> Model? {
  let api_key = self.load_kimi_api_key()
  guard api_key is Some(api_key) else { return None }
  let base_url = "https://api.moonshot.cn/v1"
  let (model_name, safe_zone_tokens) = match name {
    "kimi/kimi-k2-0905" => ("kimi-k2-0905", 262_144)
    "kimi/kimi-k2.5" => ("kimi-k2.5", 262_144)
    "kimi/moonshot-v1-8k" => ("moonshot-v1-8k", 8_000)
    "kimi/moonshot-v1-32k" => ("moonshot-v1-32k", 32_000)
    "kimi/moonshot-v1-128k" => ("moonshot-v1-128k", 128_000)
    _ => {
      let model_name = name.strip_prefix("kimi/").unwrap_or(name).to_owned()
      (model_name, 128_000)
    }
  }
  logger.info("Using Kimi model '\{model_name}'")
  let model = Model::new(
    api_key~,
    base_url~,
    name=model_name,
    model_name~,
    model_type=SaaS(Kimi),
    safe_zone_tokens~,
  )
  Some(model)
}

///|
async fn Loader::load_kimi_coding_model(self : Loader, name : String) -> Model? {
  let api_key = self.load_kimi_coding_api_key()
  guard api_key is Some(api_key) else { return None }
  let base_url = "https://api.moonshot.cn/v1"
  let (model_name, safe_zone_tokens) = match name {
    "kimi-coding/k2p5" => ("kimi-k2.5", 262_144)
    "kimi-coding/k2-0905" => ("kimi-k2-0905", 262_144)
    _ => {
      let model_name = name
        .strip_prefix("kimi-coding/")
        .unwrap_or(name)
        .to_owned()
      (model_name, 262_144)
    }
  }
  logger.info("Using Kimi Coding model '\{model_name}'")
  let model = Model::new(
    api_key~,
    base_url~,
    name=model_name,
    model_name~,
    model_type=SaaS(KimiCoding),
    safe_zone_tokens~,
  )
  Some(model)
}

///|
/// Returns a read-only view of locally configured and executable models.
///
/// Parameters:
///
/// * `self` : The loader instance to get models from.
///
/// Returns an `ArrayView[Model]` containing all cached models.
pub async fn Loader::models(self : Loader) -> ArrayView[Model] {
  self.load()
  if self.get_model() is Some(default_model) &&
    !self.models.any(fn(model) { model.name == default_model.name }) {
    self.models.push(default_model)
  }
  self.models
}

///|
pub async fn load(
  home? : StringView,
  cwd? : StringView,
  name? : String,
) -> Model? {
  Loader::new(home?, cwd?).get_model(name?)
}

///|
async fn Loader::read_config_resource(
  self : Loader,
  path : StringView,
) -> String? {
  match self.resource_reader {
    Some(reader) => reader(path)
    None => Some(@fsx.read_file(path)) catch { _ => None }
  }
}

///|
/// Copy the same configured scope with an explicit resource reader. Denials propagate.
pub async fn Loader::with_resource_reader(
  self : Loader,
  reader : async (StringView) -> String?,
) -> Loader {
  Loader::new(home=self.home, cwd=self.cwd, resource_reader=reader)
}
