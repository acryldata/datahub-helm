# Complete DataHub Helm Chart Values Reference

This document provides a comprehensive reference for every single configurable value in the DataHub Helm chart.

**v1.7.0 defaults of note:** `global.datahub.systemUpdate.zdu.enable` defaults to `true` (`ZDU_STAGE_20`; scale-down is suppressed while ZDU is on); `global.datahub.i18n.enabled` defaults to `true` (`I18N_ENABLED`); `global.datahub.encryptionKey.callerGuardMode` defaults to `ENFORCE` (browser/user-PAT secret decrypt blocked — use datahub-actions with system credentials); `datahub-gms.theme_v2.toggeable` defaults to `false` (V2-only UI). Prefer `global.datahub.objectStorage` over legacy `global.datahub.gms.s3`.

## Global Values

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.strict_mode</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable strict validation mode for Helm chart configurations. Validates that all required features and dependencies are properly configured. Recommended to keep enabled for production deployments.</td>
</tr>
<tr>
<td><code>global.graph_service_impl</code></td>
<td>string</td>
<td><code>elasticsearch</code></td>
<td>Graph service implementation backend. Choose between <code>elasticsearch</code> (recommended for simplified deployments) or <code>neo4j</code> (for advanced graph queries). Controls how DataHub stores and queries relationship data.</td>
</tr>
<tr>
<td><code>global.datahub_analytics_enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable DataHub usage analytics collection. Tracks platform usage patterns, feature adoption, and performance metrics to improve the DataHub experience.</td>
</tr>
<tr>
<td><code>global.datahub_standalone_consumers_enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Enable standalone Kafka consumers for metadata processing. When enabled, consumers run as separate services rather than embedded within other DataHub components.</td>
</tr>
<tr>
<td><code>global.imageRegistry</code></td>
<td>string</td>
<td><code>docker.io</code></td>
<td>Default Docker registry for DataHub container images. Can be overridden for air-gapped environments or private registries.</td>
</tr>
</tbody>
</table>

### Global Elasticsearch Configuration

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.elasticsearch.host</code></td>
<td>string</td>
<td><code>elasticsearch-master</code></td>
<td>Elasticsearch/OpenSearch cluster endpoint hostname. Used for search indexing, graph queries, and metadata discovery.</td>
</tr>
<tr>
<td><code>global.elasticsearch.port</code></td>
<td>string</td>
<td><code>9200</code></td>
<td>Port number for Elasticsearch/OpenSearch cluster connection.</td>
</tr>
<tr>
<td><code>&lt;subchart&gt;.elasticsearch.threadCount</code></td>
<td>integer</td>
<td>—</td>
<td>Optional per-component setting for <code>ELASTICSEARCH_THREAD_COUNT</code> (Spring <code>elasticsearch.threadCount</code>). Set under the umbrella dependency key for that workload, for example <code>datahub-gms.elasticsearch.threadCount</code>, <code>datahub-mae-consumer.elasticsearch.threadCount</code>, or <code>datahub-mce-consumer.elasticsearch.threadCount</code>. When unset, the env var is omitted and the application default applies. Use an integer ≥ 1 in YAML (unquoted); prefer <code>helm upgrade --set datahub-gms.elasticsearch.threadCount=4</code> over <code>--set-string</code> so the value is not coerced to a string.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.elasticsearch.threadCount</code></td>
<td>integer</td>
<td>—</td>
<td>Optional setting for system-update and other jobs that use <code>datahub.upgrade.env</code>. Rendered via <code>datahub.elasticsearch.threadCount.env.systemUpdate</code>. Same integer ≥ 1 guidance as for subchart <code>elasticsearch.threadCount</code>.</td>
</tr>
<tr>
<td><code>global.elasticsearch.skipcheck</code></td>
<td>string</td>
<td><code>false</code></td>
<td>Skip Elasticsearch cluster health checks during startup. Useful for development environments or when cluster health checks are handled externally.</td>
</tr>
<tr>
<td><code>global.elasticsearch.insecure</code></td>
<td>string</td>
<td><code>false</code></td>
<td>Allow insecure (non-SSL) connections to Elasticsearch. Should be disabled in production environments for security compliance.</td>
</tr>
<tr>
<td><code>global.elasticsearch.useSSL</code></td>
<td>string</td>
<td><code>false</code></td>
<td>Enable SSL/TLS encryption for Elasticsearch connections. Required for secure connections to managed services and production deployments.</td>
</tr>
<tr>
<td><code>global.elasticsearch.indexPrefix</code></td>
<td>string</td>
<td><code></code></td>
<td>Prefix for all Elasticsearch indices created by DataHub. Useful for multi-tenant deployments or when sharing Elasticsearch clusters with other applications.</td>
</tr>
</tbody>
</table>

### Global Elasticsearch Index Configuration

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.elasticsearch.index.enableMappingsReindex</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable automatic reindexing when Elasticsearch field mappings change. Ensures search functionality remains consistent when metadata schema evolves.</td>
</tr>
<tr>
<td><code>global.elasticsearch.index.enableSettingsReindex</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable automatic reindexing when Elasticsearch index settings are updated. Maintains optimal search performance when index configurations are modified.</td>
</tr>
<tr>
<td><code>global.elasticsearch.index.settingsOverrides</code></td>
<td>string/object</td>
<td><code></code></td>
<td>Custom Elasticsearch index settings to override defaults. Allows fine-tuning of index configurations for specific performance or functionality requirements.</td>
</tr>
<tr>
<td><code>global.elasticsearch.index.entitySettingsOverrides</code></td>
<td>string/object</td>
<td><code></code></td>
<td>Entity-specific Elasticsearch index settings. Enables different index configurations for different types of metadata entities (datasets, users, etc.).</td>
</tr>
<tr>
<td><code>global.elasticsearch.index.refreshIntervalSeconds</code></td>
<td>integer</td>
<td><code>1</code></td>
<td>Time interval (in seconds) between Elasticsearch index refreshes. Controls how quickly new metadata becomes searchable after ingestion. Lower values improve real-time search but increase cluster load.</td>
</tr>
<tr>
<td><code>global.elasticsearch.index.upgrade.cloneIndices</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Clone existing indices during DataHub upgrades. Preserves existing metadata and search functionality during version upgrades and schema migrations.</td>
</tr>
<tr>
<td><code>global.elasticsearch.index.upgrade.allowDocCountMismatch</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Allow document count differences during index upgrades. Useful for development environments but may indicate data loss in production.</td>
</tr>
<tr>
<td><code>global.elasticsearch.index.upgrade.reindexOptimizationEnabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable optimized reindexing during upgrades. Improves upgrade performance by using efficient bulk operations and parallel processing.</td>
</tr>
<tr>
<td><code>global.elasticsearch.index.upgrade.catchUpSqlPageSize</code></td>
<td>integer</td>
<td><code>50</code></td>
<td>SQL page size for incremental reindex catch-up MCL emission.</td>
</tr>
<tr>
<td><code>global.elasticsearch.index.upgrade.catchUpFlushInterval</code></td>
<td>integer</td>
<td><code>500</code></td>
<td>Row count between producer flush and checkpoint during catch-up.</td>
</tr>
<tr>
<td><code>global.elasticsearch.index.upgrade.catchUpFlushBytesThreshold</code></td>
<td>string / integer</td>
<td><code>"134217728"</code></td>
<td>Metadata-column char proxy for early catch-up flush (128 MiB). Set to 0 to disable byte-based flush. Keep quoted in values.yaml — unquoted large ints can render as scientific notation in env vars and break Spring long binding.</td>
</tr>
</tbody>
</table>

### Global Elasticsearch Search Configuration

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.elasticsearch.search.maxTermBucketSize</code></td>
<td>integer</td>
<td><code>20</code></td>
<td>Maximum number of terms returned in search aggregations. Controls the breadth of search suggestions and autocomplete results.</td>
</tr>
<tr>
<td><code>global.elasticsearch.search.exactMatch.exclusive</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Enable exclusive exact matching in search queries. When enabled, only exact matches are returned, excluding partial or fuzzy matches.</td>
</tr>
<tr>
<td><code>global.elasticsearch.search.exactMatch.withPrefix</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Include prefix matching in exact search results. Allows finding entities that start with the search term while maintaining exact match relevance.</td>
</tr>
<tr>
<td><code>global.elasticsearch.search.exactMatch.exactFactor</code></td>
<td>float</td>
<td><code>2.0</code></td>
<td>Boost factor for exact matches in search relevance scoring. Higher values prioritize exact matches over partial or fuzzy matches.</td>
</tr>
<tr>
<td><code>global.elasticsearch.search.exactMatch.prefixFactor</code></td>
<td>float</td>
<td><code>1.6</code></td>
<td>Boost factor for prefix matches in search relevance scoring. Controls how much prefix matches are prioritized in search results.</td>
</tr>
<tr>
<td><code>global.elasticsearch.search.exactMatch.caseSensitivityFactor</code></td>
<td>float</td>
<td><code>0.7</code></td>
<td>Penalty factor for case-insensitive matches. Reduces relevance score for matches that don't preserve the original case.</td>
</tr>
<tr>
<td><code>global.elasticsearch.search.exactMatch.enableStructured</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable structured exact matching for complex queries. Supports field-specific searches and advanced query syntax.</td>
</tr>
<tr>
<td><code>global.elasticsearch.search.graph.timeoutSeconds</code></td>
<td>integer</td>
<td><code>50</code></td>
<td>Timeout (in seconds) for graph-based search queries. Controls how long DataHub waits for complex relationship queries before timing out.</td>
</tr>
<tr>
<td><code>global.elasticsearch.search.graph.batchSize</code></td>
<td>integer</td>
<td><code>1000</code></td>
<td>Number of entities processed per batch in graph search operations. Balances memory usage with search performance for large datasets.</td>
</tr>
<tr>
<td><code>global.elasticsearch.search.graph.maxResult</code></td>
<td>integer</td>
<td><code>10000</code></td>
<td>Maximum number of results returned by graph search queries. Prevents memory issues with very large result sets.</td>
</tr>
<tr>
<td><code>global.elasticsearch.search.custom</code></td>
<td>object</td>
<td><code>{}</code></td>
<td>Custom search configurations. Allows fine-tuning of search behavior for specific use cases or data types.</td>
</tr>
</tbody>
</table>

### Global Elasticsearch Entity Index (Search V3 rollout)

OSS `application.yaml` serves Search V3 when these switches are unset. The chart always emits them. `global.elasticsearch.entityIndex.mode` selects a preset; set an individual flag to override that preset. Semantic search follows keyword read. Setting `semanticReadEnabled` fails the render. Hybrid read is omitted unless set.

| mode | V2 enabled | V3 write | V3 keyword read | Query templates |
|------|------------|----------|-----------------|-----------------|
| `v2` (default) | true | false | false | false |
| `migrate` | true | true | false | false |
| `v3` | false | true | true | true |

The documented default mode remains `v2`. No mode turns on `ELASTICSEARCH_ENTITY_INDEX_V3_CUTOVER_ACKNOWLEDGED`; see `cutoverAcknowledged` below.

`v2` and `migrate` are unchanged by the startup read hold. `migrate` keeps V2 as the read path and also writes V3 so system-update can build and fill `*index_v3`.

`v3` is the configured target: the chart emits V2 off, V3 write on, keyword read on, and query templates on. Semantic search follows keyword read. With `cutoverAcknowledged` false, a process that still has a V2 entity index holds reads on V2 until each paired V3 index is stamped complete, then GMS, the MAE consumer, and the MCE consumer must restart together before reads move.

Index flags are set on GMS, the MAE and MCE consumers, system-update (blocking and non-blocking), restore-indices, and the hourly system-update cron. `SEARCH_V3_TEMPLATES_ENABLED` is set on GMS only.

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.elasticsearch.entityIndex.mode</code></td>
<td>string</td>
<td><code>v2</code></td>
<td>Search entity index preset: <code>v2</code>, <code>migrate</code>, or <code>v3</code>. An unknown value fails the render. See the table above for the env vars each preset emits.</td>
</tr>
<tr>
<td><code>global.elasticsearch.entityIndex.v2Enabled</code></td>
<td>boolean</td>
<td>preset</td>
<td>Overrides <code>ELASTICSEARCH_ENTITY_INDEX_V2_ENABLED</code>. Omit to follow <code>mode</code>.</td>
</tr>
<tr>
<td><code>global.elasticsearch.entityIndex.v3Enabled</code></td>
<td>boolean</td>
<td>preset</td>
<td>Overrides <code>ELASTICSEARCH_ENTITY_INDEX_V3_ENABLED</code> (V3 writes). Omit to follow <code>mode</code>.</td>
</tr>
<tr>
<td><code>global.elasticsearch.entityIndex.keywordReadEnabled</code></td>
<td>boolean</td>
<td>preset</td>
<td>Overrides <code>ELASTICSEARCH_ENTITY_INDEX_V3_KEYWORD_READ_ENABLED</code>. Semantic search follows this switch. Omit to follow <code>mode</code>.</td>
</tr>
<tr>
<td><code>global.elasticsearch.entityIndex.templatesEnabled</code></td>
<td>boolean</td>
<td>preset</td>
<td>Overrides <code>SEARCH_V3_TEMPLATES_ENABLED</code> on GMS. Omit to follow <code>mode</code>. Not set on consumers or upgrade jobs.</td>
</tr>
<tr>
<td><code>global.elasticsearch.entityIndex.cutoverAcknowledged</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Sets <code>ELASTICSEARCH_ENTITY_INDEX_V3_CUTOVER_ACKNOWLEDGED</code> on GMS, the MAE and MCE consumers, system-update (blocking and non-blocking), restore-indices, and the hourly system-update cron. No mode turns it on. Set it to true for the upgrade of an install that already reads V3 with V2 off and whose V2 indices are not stamped retired. That start stamps them retired and keeps reading V3. Later starts trust the stamp and ignore this flag, so leaving it set is safe. While it is true and some V2 index is not yet stamped, a start where some paired V3 indices are ready and another is missing, incomplete, empty while its V2 index has documents, or unreadable stops GMS and the consumers instead of serving V2; system-update continues. If no pair is ready, the start keeps reading V2, unless a paired V3 index's listing or mapping cannot be read or a document count fails: that start stops GMS and the consumers even when no pair is ready, and system-update continues. Index flags set through <code>extraEnvs</code> are not visible to the chart, so set this explicitly for that upgrade.</td>
</tr>
<tr>
<td><code>global.elasticsearch.entityIndex.hybridReadEnabled</code></td>
<td>boolean</td>
<td>unset</td>
<td>When set, emits <code>ELASTICSEARCH_ENTITY_INDEX_V3_HYBRID_READ_ENABLED</code>. Unset leaves the application default (false).</td>
</tr>
</tbody>
</table>

### Second search cluster and OpenSearch 3 cutover

`global.elasticsearch.host`, `port`, `auth`, and `iam` configure the **primary** cluster. `global.elasticsearch.clusters.secondary` adds an optional second cluster, and `global.elasticsearch.componentCluster` chooses which cluster hosts each subsystem. Use them to move Search V3, and eventually everything else, onto a new OpenSearch 3 cluster while the old OpenSearch 2 or Elasticsearch cluster keeps serving.

The variables go to GMS, the MAE and MCE consumers, system-update (blocking and non-blocking), restore-indices, and the hourly system-update cron. Nothing is emitted unless the secondary is enabled or a component is routed. The render fails if a component names `secondary` while it is disabled, if a component key or cluster name is unknown, or if the secondary has neither `uri` nor `host`.

GMS readiness (`/check/ready`, `/health/detailed`) requires every configured cluster to be non-RED. Semantic and hybrid V3 reads need OpenSearch 3.5+ or Elasticsearch 8.18+ on the Search V3 cluster. The prerequisites chart can run a local OpenSearch 3 cluster with `opensearch3.enabled: true` (Service `opensearch3-cluster-master`).

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.elasticsearch.clusters.secondary.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Configure the second cluster. Requires <code>uri</code> or <code>host</code>.</td>
</tr>
<tr>
<td><code>global.elasticsearch.clusters.secondary.uri</code></td>
<td>string</td>
<td>unset</td>
<td><code>ELASTICSEARCH_CLUSTERS_SECONDARY_URI</code> as <code>scheme://host:port[/pathPrefix]</code>. Wins over <code>host</code>/<code>port</code>/<code>useSSL</code>.</td>
</tr>
<tr>
<td><code>global.elasticsearch.clusters.secondary.host</code> / <code>port</code> / <code>useSSL</code></td>
<td>string / string / boolean</td>
<td>unset / <code>9200</code> / <code>false</code></td>
<td>Builds the URI when <code>uri</code> is unset.</td>
</tr>
<tr>
<td><code>global.elasticsearch.clusters.secondary.auth.username</code></td>
<td>string</td>
<td>unset</td>
<td><code>ELASTICSEARCH_CLUSTERS_SECONDARY_USERNAME</code>.</td>
</tr>
<tr>
<td><code>global.elasticsearch.clusters.secondary.auth.password</code></td>
<td>object</td>
<td>unset</td>
<td><code>value</code>, or <code>secretRef</code> plus <code>secretKey</code>. Sets <code>ELASTICSEARCH_CLUSTERS_SECONDARY_PASSWORD</code>.</td>
</tr>
<tr>
<td><code>global.elasticsearch.clusters.secondary.iam.enabled</code> / <code>region</code></td>
<td>boolean / string</td>
<td><code>false</code> / unset</td>
<td>AWS IAM auth for the second cluster (<code>..._OPENSEARCH_USE_AWS_IAM_AUTH</code>, <code>..._REGION</code>). Independent of the primary IAM settings.</td>
</tr>
<tr>
<td><code>global.elasticsearch.clusters.secondary.engineType</code> / <code>autoDetect</code> / <code>shimEnabled</code> / <code>engineVersion</code></td>
<td>string / boolean / boolean / string</td>
<td><code>AUTO_DETECT</code> / <code>true</code> / <code>true</code> / unset</td>
<td>Search client shim for the second cluster. The engine is detected separately from primary; set <code>OPENSEARCH_3</code> to pin it. <code>engineVersion</code> skips the cluster info probe.</td>
</tr>
<tr>
<td><code>global.elasticsearch.clusters.secondary.dataNodeCount</code> / <code>numShards</code> / <code>numReplicas</code></td>
<td>integer</td>
<td>unset</td>
<td>Sizing for indices created on the second cluster. Never copied from primary.</td>
</tr>
<tr>
<td><code>global.elasticsearch.clusters.secondary.indexPrefix</code> / <code>threadCount</code></td>
<td>string / integer</td>
<td>unset</td>
<td>Index prefix override (blank inherits <code>indexPrefix</code>) and client thread count for the second cluster.</td>
</tr>
<tr>
<td><code>global.elasticsearch.componentCluster.&lt;component&gt;</code></td>
<td>string</td>
<td>unset (primary)</td>
<td><code>primary</code> or <code>secondary</code> for <code>searchV2</code>, <code>searchV3</code>, <code>semantic</code>, <code>graph</code>, <code>timeseries</code>, <code>systemMetadata</code>, <code>usage</code>. Sets <code>ELASTICSEARCH_COMPONENT_CLUSTER_*</code>.</td>
</tr>
</tbody>
</table>

#### Cutover phases

Each phase is one chart upgrade. Keep `indexPrefix` the same on both clusters so the final promotion does not rename indices.

1. **Attach OS3 and dual-write Search V3.** Search still reads V2 on the old cluster. System-update builds and fills `*index_v3` on OS3 from SQL.

   ```yaml
   global:
     elasticsearch:
       entityIndex:
         mode: migrate
       clusters:
         secondary:
           enabled: true
           host: opensearch3-cluster-master
           port: "9200"
       componentCluster:
         searchV3: secondary
   ```

2. **Read Search V3 from OS3.** This sets `mode: v3`. A process that still has a V2 entity index holds reads on V2 until each paired V3 index is stamped complete. Restart GMS, the MAE consumer, and the MCE consumer together after that.

   ```yaml
   global:
     elasticsearch:
       entityIndex:
         mode: v3
   ```

3. **Move graph, system metadata, and semantic.** These are rebuilt from SQL. After the upgrade, run restore indices once: `kubectl create job --from=cronjob/<release>-datahub-restore-indices-job-template restore-indices-os3` (requires `datahubUpgrade.enabled: true`).

   ```yaml
   global:
     elasticsearch:
       componentCluster:
         searchV3: secondary
         graph: secondary
         systemMetadata: secondary
         semantic: secondary
   ```

4. **Move timeseries and usage.** Timeseries aspects (profiles, assertion runs, operations) and usage events are stored only in the search engine, not in SQL, so restore indices cannot rebuild them and the chart cannot copy them. Copy them before routing: remote `_reindex` on OS3 with `source.remote` pointing at the old cluster (`*aspect_v1` indices and the usage event data stream), or a snapshot restore. The alternative is to accept losing that history. Then add `timeseries: secondary` and `usage: secondary`.

5. **Promote OS3 to primary.** Move the OS3 connection into `global.elasticsearch.host`, `port`, `auth`, and `iam`. Set `clusters.secondary.enabled: false` and remove every `componentCluster` override. Index names stay the same, so nothing is rebuilt. After that the old cluster can be decommissioned.

Starting from Elasticsearch instead of OpenSearch 2 follows the same phases. The secondary engine is detected on its own, so primary can stay pinned to `ELASTICSEARCH_8`.

### Global Semantic Search Configuration

<table>
<thead>
<tr>
<th>Parameter</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.datahub.semantic_search.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td><strong>[BETA]</strong> Enable semantic search (vector similarity search) functionality. Requires documents with embeddings and Elasticsearch/OpenSearch with k-NN plugin support. When enabled, allows finding semantically similar entities based on meaning rather than just keyword matching. <strong>Note:</strong> Currently in beta - only the <code>document</code> entity type is officially supported.</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.enabledEntities</code></td>
<td>string</td>
<td><code>"document"</code></td>
<td>Comma-separated list of entity types for which semantic search indices are created. <strong>Only <code>"document"</code> is officially supported.</strong> Other entity types (e.g., "chart", "dashboard") may work but your mileage may vary (YMMV).</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.vectorDimension</code></td>
<td>integer</td>
<td><code>3072</code></td>
<td><strong>CRITICAL:</strong> Vector dimension that must exactly match your embedding model output. text-embedding-3-large: 3072, text-embedding-3-small: 1536, Cohere/Bedrock: 1024. Mismatch will cause semantic search to fail.</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.provider.type</code></td>
<td>string</td>
<td><code>"openai"</code></td>
<td>Embedding provider type. Supported values: <code>"openai"</code>, <code>"aws-bedrock"</code>, or <code>"cohere"</code>.</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.provider.openai.apiKey.secretRef</code></td>
<td>string</td>
<td><code>""</code></td>
<td><strong>OpenAI only:</strong> Name of Kubernetes secret containing the OpenAI API key. Recommended approach for production deployments.</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.provider.openai.apiKey.secretKey</code></td>
<td>string</td>
<td><code>""</code></td>
<td><strong>OpenAI only:</strong> Key within the Kubernetes secret that contains the OpenAI API key value.</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.provider.openai.apiKey.value</code></td>
<td>string</td>
<td><code>""</code></td>
<td><strong>OpenAI only:</strong> OpenAI API key as plain text. Not recommended for production - use secretRef instead.</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.provider.openai.model</code></td>
<td>string</td>
<td><code>"text-embedding-3-large"</code></td>
<td><strong>OpenAI only:</strong> OpenAI embedding model to use. Options: <code>text-embedding-3-large</code> (3072 dimensions, higher quality) or <code>text-embedding-3-small</code> (1536 dimensions, cost-effective).</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.provider.openai.endpoint</code></td>
<td>string</td>
<td><code>"https://api.openai.com/v1/embeddings"</code></td>
<td><strong>OpenAI only:</strong> OpenAI API endpoint. Customize for Azure OpenAI or other OpenAI-compatible services.</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.provider.bedrock.modelId</code></td>
<td>string</td>
<td><code>"cohere.embed-english-v3"</code></td>
<td><strong>AWS Bedrock only:</strong> Bedrock model ID for embeddings (e.g., "cohere.embed-english-v3" with 1024 dimensions).</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.provider.bedrock.awsRegion</code></td>
<td>string</td>
<td><code>"us-west-2"</code></td>
<td><strong>AWS Bedrock only:</strong> AWS region where Bedrock is available (e.g., "us-west-2", "us-east-1").</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.provider.cohere.apiKey.secretRef</code></td>
<td>string</td>
<td><code>""</code></td>
<td><strong>Cohere only:</strong> Name of Kubernetes secret containing the Cohere API key.</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.provider.cohere.apiKey.secretKey</code></td>
<td>string</td>
<td><code>""</code></td>
<td><strong>Cohere only:</strong> Key within the Kubernetes secret that contains the Cohere API key value.</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.provider.cohere.apiKey.value</code></td>
<td>string</td>
<td><code>""</code></td>
<td><strong>Cohere only:</strong> Cohere API key as plain text. Not recommended for production - use secretRef instead.</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.provider.cohere.model</code></td>
<td>string</td>
<td><code>"embed-english-v3.0"</code></td>
<td><strong>Cohere only:</strong> Cohere embedding model to use (1024 dimensions).</td>
</tr>
<tr>
<td><code>global.datahub.semantic_search.provider.cohere.endpoint</code></td>
<td>string</td>
<td><code>"https://api.cohere.ai/v1/embed"</code></td>
<td><strong>Cohere only:</strong> Cohere API endpoint. Can customize for self-hosted Cohere endpoints.</td>
</tr>
</tbody>
</table>

### Global Object Storage Configuration

GMS product-asset / file-upload storage (`datahub.objectStorage` in DataHub `application.yaml`). Prefer `uri` (`DATAHUB_OBJECT_STORAGE_URI`). Legacy `global.datahub.gms.s3.bucketName` / `roleArn` still map to `DATAHUB_BUCKET_NAME` / `DATAHUB_ROLE_ARN` when `objectStorage` is unset.

<table>
<thead>
<tr>
<th>Parameter</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.datahub.objectStorage.uri</code></td>
<td>string</td>
<td><em>unset</em></td>
<td>Preferred storage URI: <code>s3://bucket</code>, <code>s3://bucket/prefix</code>, <code>gs://...</code>, or <code>file:///...</code>. Sets <code>DATAHUB_OBJECT_STORAGE_URI</code>.</td>
</tr>
<tr>
<td><code>global.datahub.objectStorage.bucket</code></td>
<td>string</td>
<td><em>unset</em></td>
<td>Legacy bucket name when <code>uri</code> is unset. Sets <code>DATAHUB_BUCKET_NAME</code>. Alias: <code>bucketName</code>.</td>
</tr>
<tr>
<td><code>global.datahub.objectStorage.roleArn</code></td>
<td>string</td>
<td><em>unset</em></td>
<td>AWS IAM role ARN to assume for S3. Sets <code>DATAHUB_ROLE_ARN</code>.</td>
</tr>
<tr>
<td><code>global.datahub.objectStorage.path</code></td>
<td>string</td>
<td><em>unset</em></td>
<td>Legacy path/prefix when <code>uri</code> is unset. Sets <code>DATAHUB_OBJECT_STORAGE_PATH</code>.</td>
</tr>
<tr>
<td><code>global.datahub.objectStorage.provider</code></td>
<td>string</td>
<td><em>unset</em></td>
<td>Legacy provider when <code>uri</code> is unset. Sets <code>DATAHUB_OBJECT_STORAGE_PROVIDER</code>.</td>
</tr>
<tr>
<td><code>global.datahub.objectStorage.assetPathPrefix</code></td>
<td>string</td>
<td><em>unset</em> (app default <code>product_assets</code>)</td>
<td>Sets <code>DATAHUB_S3_ASSET_PATH_PREFIX</code> when set.</td>
</tr>
<tr>
<td><code>global.datahub.objectStorage.presignedUploadUrlExpirationSeconds</code></td>
<td>integer</td>
<td><em>unset</em> (app default <code>3600</code>)</td>
<td>Sets <code>DATAHUB_PRESIGNED_UPLOAD_URL_EXPIRATION_SECONDS</code> when set.</td>
</tr>
<tr>
<td><code>global.datahub.objectStorage.presignedDownloadUrlExpirationSeconds</code></td>
<td>integer</td>
<td><em>unset</em> (app default <code>3600</code>)</td>
<td>Sets <code>DATAHUB_PRESIGNED_DOWNLOAD_URL_EXPIRATION_SECONDS</code> when set.</td>
</tr>
<tr>
<td><code>global.datahub.objectStorage.multipartThresholdBytes</code></td>
<td>integer</td>
<td><em>unset</em></td>
<td>Sets <code>OBJECT_STORAGE_MULTIPART_THRESHOLD_BYTES</code> when set.</td>
</tr>
<tr>
<td><code>global.datahub.objectStorage.multipartPartSizeBytes</code></td>
<td>integer</td>
<td><em>unset</em></td>
<td>Sets <code>OBJECT_STORAGE_MULTIPART_PART_SIZE_BYTES</code> when set.</td>
</tr>
<tr>
<td><code>global.datahub.gms.s3.bucketName</code></td>
<td>string</td>
<td><em>unset</em></td>
<td><strong>Deprecated.</strong> Legacy alias for bucket; prefer <code>global.datahub.objectStorage</code>.</td>
</tr>
<tr>
<td><code>global.datahub.gms.s3.roleArn</code></td>
<td>string</td>
<td><em>unset</em></td>
<td><strong>Deprecated.</strong> Legacy alias for role ARN; prefer <code>global.datahub.objectStorage.roleArn</code>.</td>
</tr>
</tbody>
</table>

### Global Entity Graph Cache Configuration

GMS-only, opt-in cache for domain/container/glossary hierarchies and group membership (see DataHub `docs/deploy/gms-entity-graph-cache.md`). The chart default is disabled when `entity_graph_cache` is unset. Standalone MAE/MCE consumers and all datahub-upgrade jobs (including system-update) always receive `ENTITY_GRAPH_CACHE_ENABLED=false`.

<table>
<thead>
<tr>
<th>Parameter</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.datahub.entity_graph_cache.enabled</code></td>
<td>boolean</td>
<td><em>unset</em> (chart: <code>false</code>)</td>
<td>Enable entity graph cache on <strong>datahub-gms</strong> only. Sets <code>ENTITY_GRAPH_CACHE_ENABLED</code>. Requires a GMS image that includes the entity graph cache feature. When <code>true</code> on single-replica GMS, the chart provisions Hazelcast (headless service, port 5701, <code>SEARCH_SERVICE_HAZELCAST_SERVICE_NAME</code>). DataHub <code>application.yaml</code> defaults this to <code>true</code> when the env var is unset on GMS; this chart explicitly sets the env var so the default install stays off until opted in.</td>
</tr>
<tr>
<td><code>global.datahub.entity_graph_cache.configJson</code></td>
<td>string</td>
<td><em>unset</em></td>
<td>Optional JSON overlay merged at startup. Sets <code>ENTITY_GRAPH_CACHE_CONFIG_JSON</code> on GMS when non-empty (per-graph bounds, <code>population.intervalSeconds</code>, etc.). Omitted from manifests when unset. <code>ENTITY_GRAPH_CACHE_CONFIG_FILE*</code> env vars are not set by the chart; GMS uses bundled <code>entity-graph-cache.yaml</code> via application defaults when enabled.</td>
</tr>
</tbody>
</table>

### Global Kafka Configuration

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.kafka.bootstrap.server</code></td>
<td>string</td>
<td><code>prerequisites-kafka:9092</code></td>
<td>Kafka broker address. Used for metadata change event streaming, real-time notifications, and inter-service communication in DataHub's event-driven architecture.</td>
</tr>
<tr>
<td><code>global.kafka.zookeeper.server</code></td>
<td>string</td>
<td><code>prerequisites-zookeeper:2181</code></td>
<td>Zookeeper server address for Kafka cluster coordination.</td>
</tr>
<tr>
<td><code>global.kafka.topics.metadata_change_event_name</code></td>
<td>string</td>
<td><code>MetadataChangeEvent_v4</code></td>
<td>Kafka topic name for metadata change events.</td>
</tr>
<tr>
<td><code>global.kafka.topics.failed_metadata_change_event_name</code></td>
<td>string</td>
<td><code>FailedMetadataChangeEvent_v4</code></td>
<td>Kafka topic name for failed metadata change events.</td>
</tr>
<tr>
<td><code>global.kafka.topics.metadata_audit_event_name</code></td>
<td>string</td>
<td><code>MetadataAuditEvent_v4</code></td>
<td>Kafka topic name for metadata audit events.</td>
</tr>
<tr>
<td><code>global.kafka.topics.datahub_usage_event_name</code></td>
<td>string</td>
<td><code>DataHubUsageEvent_v1</code></td>
<td>Kafka topic name for usage events.</td>
</tr>
<tr>
<td><code>global.kafka.topics.metadata_change_proposal_topic_name</code></td>
<td>string</td>
<td><code>MetadataChangeProposal_v1</code></td>
<td>Kafka topic name for metadata change proposals.</td>
</tr>
<tr>
<td><code>global.kafka.topics.failed_metadata_change_proposal_topic_name</code></td>
<td>string</td>
<td><code>FailedMetadataChangeProposal_v1</code></td>
<td>Kafka topic name for failed metadata change proposals.</td>
</tr>
<tr>
<td><code>global.kafka.topics.metadata_change_log_versioned_topic_name</code></td>
<td>string</td>
<td><code>MetadataChangeLog_Versioned_v1</code></td>
<td>Kafka topic name for versioned metadata change logs.</td>
</tr>
<tr>
<td><code>global.kafka.topics.metadata_change_log_timeseries_topic_name</code></td>
<td>string</td>
<td><code>MetadataChangeLog_Timeseries_v1</code></td>
<td>Kafka topic name for timeseries metadata change logs.</td>
</tr>
<tr>
<td><code>global.kafka.topics.platform_event_topic_name</code></td>
<td>string</td>
<td><code>PlatformEvent_v1</code></td>
<td>Kafka topic name for platform events.</td>
</tr>
<tr>
<td><code>global.kafka.topics.datahub_upgrade_history_topic_name</code></td>
<td>string</td>
<td><code>DataHubUpgradeHistory_v1</code></td>
<td>Kafka topic name for upgrade history events.</td>
</tr>
<tr>
<td><code>global.kafka.consumer_groups.datahub_upgrade_history_kafka_consumer_group_id</code></td>
<td>object</td>
<td><code>{}</code></td>
<td>Consumer group configuration for upgrade history events.</td>
</tr>
<tr>
<td><code>global.kafka.consumer_groups.datahub_actions_doc_propagation_consumer_group_id</code></td>
<td>string</td>
<td><code>datahub_doc_propagation_action</code></td>
<td>Consumer group ID for document propagation actions.</td>
</tr>
<tr>
<td><code>global.kafka.consumer_groups.datahub_actions_ingestion_executor_consumer_group_id</code></td>
<td>string</td>
<td><code>ingestion_executor</code></td>
<td>Consumer group ID for ingestion executor actions.</td>
</tr>
<tr>
<td><code>global.kafka.consumer_groups.datahub_actions_slack_consumer_group_id</code></td>
<td>string</td>
<td><code>datahub_slack_action</code></td>
<td>Consumer group ID for Slack actions.</td>
</tr>
<tr>
<td><code>global.kafka.consumer_groups.datahub_actions_teams_consumer_group_id</code></td>
<td>string</td>
<td><code>datahub_teams_action</code></td>
<td>Consumer group ID for Teams actions.</td>
</tr>
<tr>
<td><code>global.kafka.consumer_groups.datahub_usage_event_kafka_consumer_group_id</code></td>
<td>string</td>
<td><code>datahub-usage-event-consumer-job-client</code></td>
<td>Consumer group ID for usage events.</td>
</tr>
<tr>
<td><code>global.kafka.consumer_groups.metadata_change_log_kafka_consumer_group_id</code></td>
<td>string</td>
<td><code>generic-mae-consumer-job-client</code></td>
<td>Consumer group ID for metadata change logs.</td>
</tr>
<tr>
<td><code>global.kafka.consumer_groups.platform_event_kafka_consumer_group_id</code></td>
<td>string</td>
<td><code>generic-platform-event-job-client</code></td>
<td>Consumer group ID for platform events.</td>
</tr>
<tr>
<td><code>global.kafka.consumer_groups.metadata_change_event_kafka_consumer_group_id</code></td>
<td>string</td>
<td><code>mce-consumer-job-client</code></td>
<td>Consumer group ID for metadata change events.</td>
</tr>
<tr>
<td><code>global.kafka.consumer_groups.metadata_change_proposal_kafka_consumer_group_id</code></td>
<td>string</td>
<td><code>generic-mce-consumer-job-client</code></td>
<td>Consumer group ID for metadata change proposals.</td>
</tr>
<tr>
<td><code>global.kafka.maxMessageBytes</code></td>
<td>string</td>
<td><code>5242880</code></td>
<td>Maximum message size (5MB) for Kafka topics. Controls the size limit for metadata change events.</td>
</tr>
<tr>
<td><code>global.kafka.producer.compressionType</code></td>
<td>string</td>
<td><code>none</code></td>
<td>Compression algorithm for Kafka producers. Reduces network bandwidth and storage requirements for metadata events.</td>
</tr>
<tr>
<td><code>global.kafka.producer.maxRequestSize</code></td>
<td>string</td>
<td><code>5242880</code></td>
<td>Maximum request size (5MB) for Kafka producers. Controls the size limit for bulk metadata operations.</td>
</tr>
<tr>
<td><code>global.kafka.consumer.maxPartitionFetchBytes</code></td>
<td>string</td>
<td><code>5242880</code></td>
<td>Maximum bytes fetched per partition for Kafka consumers. Controls memory usage and processing efficiency.</td>
</tr>
<tr>
<td><code>global.kafka.consumer.stopContainerOnDeserializationError</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Stop container when Kafka message deserialization fails. Prevents data corruption from malformed messages.</td>
</tr>
<tr>
<td><code>global.kafka.precreateTopics</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Controls whether DataHub should automatically create Kafka topics during installation and upgrades. Set to <code>false</code> if you want to manage topics externally or when using managed Kafka services without topic creation permissions. This replaces the deprecated <code>kafkaSetupJob.enabled</code> flag for DataHub version 1.3.0+.</td>
</tr>
<tr>
<td><code>global.kafka.schemaregistry.type</code></td>
<td>string</td>
<td><code>INTERNAL</code></td>
<td>Type of schema registry (INTERNAL, KAFKA, AWS_GLUE). Controls how DataHub manages schema versions and compatibility for metadata events.</td>
</tr>
<tr>
<td><code>global.kafka.schemaregistry.url</code></td>
<td>string</td>
<td><code></code></td>
<td>URL for external Kafka Schema Registry. Required when using KAFKA schema registry type.</td>
</tr>
<tr>
<td><code>global.kafka.schemaregistry.configureCleanupPolicy</code></td>
<td>boolean</td>
<td><code>false</code> for INTERNAL/AWS_GLUE, <code>true</code> for KAFKA</td>
<td>Optional override to control whether DataHub configures the schema registry's cleanup policy. When not specified, defaults to <code>false</code> for INTERNAL and AWS_GLUE schema registries, and <code>true</code> for KAFKA schema registries. Set to <code>false</code> when using a managed schema registry that DataHub cannot configure directly (e.g., external services without configuration permissions).</td>
</tr>
</tbody>
</table>

### Global Kafka Metadata Change Log Configuration

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.kafka.metadataChangeLog.hooks.siblings.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable siblings hook for metadata change log processing.</td>
</tr>
<tr>
<td><code>global.kafka.metadataChangeLog.hooks.siblings.consumerGroupSuffix</code></td>
<td>string</td>
<td><code></code></td>
<td>Suffix for siblings hook consumer group.</td>
</tr>
<tr>
<td><code>global.kafka.metadataChangeLog.hooks.updateIndices.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable update indices hook for metadata change log processing.</td>
</tr>
<tr>
<td><code>global.kafka.metadataChangeLog.hooks.updateIndices.consumerGroupSuffix</code></td>
<td>string</td>
<td><code></code></td>
<td>Suffix for update indices hook consumer group.</td>
</tr>
<tr>
<td><code>global.kafka.metadataChangeLog.hooks.ingestionScheduler.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable ingestion scheduler hook for metadata change log processing.</td>
</tr>
<tr>
<td><code>global.kafka.metadataChangeLog.hooks.ingestionScheduler.consumerGroupSuffix</code></td>
<td>string</td>
<td><code></code></td>
<td>Suffix for ingestion scheduler hook consumer group.</td>
</tr>
<tr>
<td><code>global.kafka.metadataChangeLog.hooks.incidents.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable incidents hook for metadata change log processing.</td>
</tr>
<tr>
<td><code>global.kafka.metadataChangeLog.hooks.incidents.consumerGroupSuffix</code></td>
<td>string</td>
<td><code></code></td>
<td>Suffix for incidents hook consumer group.</td>
</tr>
<tr>
<td><code>global.kafka.metadataChangeLog.hooks.entityChangeEvents.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable entity change events hook for metadata change log processing.</td>
</tr>
<tr>
<td><code>global.kafka.metadataChangeLog.hooks.entityChangeEvents.consumerGroupSuffix</code></td>
<td>string</td>
<td><code></code></td>
<td>Suffix for entity change events hook consumer group.</td>
</tr>
<tr>
<td><code>global.kafka.metadataChangeLog.hooks.forms.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable forms hook for metadata change log processing.</td>
</tr>
<tr>
<td><code>global.kafka.metadataChangeLog.hooks.forms.consumerGroupSuffix</code></td>
<td>string</td>
<td><code></code></td>
<td>Suffix for forms hook consumer group.</td>
</tr>
</tbody>
</table>

### Global Neo4j Configuration

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.neo4j.host</code></td>
<td>string</td>
<td><code>prerequisites-neo4j:7474</code></td>
<td>Neo4j host and port for graph database connections.</td>
</tr>
<tr>
<td><code>global.neo4j.uri</code></td>
<td>string</td>
<td><code>bolt://prerequisites-neo4j</code></td>
<td>Neo4j bolt URI for graph database connections.</td>
</tr>
<tr>
<td><code>global.neo4j.username</code></td>
<td>string</td>
<td><code>neo4j</code></td>
<td>Neo4j username for authentication.</td>
</tr>
<tr>
<td><code>global.neo4j.password.secretRef</code></td>
<td>string</td>
<td><code>neo4j-secrets</code></td>
<td>Kubernetes secret reference containing Neo4j password.</td>
</tr>
<tr>
<td><code>global.neo4j.password.secretKey</code></td>
<td>string</td>
<td><code>neo4j-password</code></td>
<td>Secret key for Neo4j password in the referenced secret.</td>
</tr>
<tr>
<td><code>global.neo4j.password.value</code></td>
<td>string</td>
<td><code></code></td>
<td>Direct Neo4j password value (alternative to secret reference).</td>
</tr>
</tbody>
</table>

### Global SQL Configuration

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.sql.datasource.host</code></td>
<td>string</td>
<td><code>prerequisites-mysql:3306</code></td>
<td>SQL database host and port for metadata storage.</td>
</tr>
<tr>
<td><code>global.sql.datasource.hostForMysqlClient</code></td>
<td>string</td>
<td><code>prerequisites-mysql</code></td>
<td>MySQL client host for database connections.</td>
</tr>
<tr>
<td><code>global.sql.datasource.port</code></td>
<td>string</td>
<td><code>3306</code></td>
<td>SQL database port for connections.</td>
</tr>
<tr>
<td><code>global.sql.datasource.url</code></td>
<td>string</td>
<td><code>jdbc:mysql://prerequisites-mysql:3306/datahub?verifyServerCertificate=false&useSSL=true&useUnicode=yes&characterEncoding=UTF-8&enabledTLSProtocols=TLSv1.2</code></td>
<td>JDBC connection URL for SQL database.</td>
</tr>
<tr>
<td><code>global.sql.datasource.driver</code></td>
<td>string</td>
<td><code>com.mysql.cj.jdbc.Driver</code></td>
<td>JDBC driver class for SQL database.</td>
</tr>
<tr>
<td><code>global.sql.datasource.username</code></td>
<td>string</td>
<td><code>root</code></td>
<td>SQL database username for authentication.</td>
</tr>
<tr>
<td><code>global.sql.datasource.password.secretRef</code></td>
<td>string</td>
<td><code>mysql-secrets</code></td>
<td>Kubernetes secret reference containing SQL database password.</td>
</tr>
<tr>
<td><code>global.sql.datasource.password.secretKey</code></td>
<td>string</td>
<td><code>mysql-root-password</code></td>
<td>Secret key for SQL database password in the referenced secret.</td>
</tr>
<tr>
<td><code>global.sql.datasource.password.value</code></td>
<td>string</td>
<td><code></code></td>
<td>Direct SQL database password value (alternative to secret reference).</td>
</tr>
</tbody>
</table>

### Global DataHub Configuration

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>global.datahub.version</code></td>
<td>string</td>
<td><code>v1.2.0</code></td>
<td>DataHub version for container images and compatibility.</td>
</tr>
<tr>
<td><code>global.datahub.gms.protocol</code></td>
<td>string</td>
<td><code>http</code></td>
<td>Protocol for GMS service communication.</td>
</tr>
<tr>
<td><code>global.datahub.gms.port</code></td>
<td>string</td>
<td><code>8080</code></td>
<td>Port for GMS service communication.</td>
</tr>
<tr>
<td><code>global.datahub.gms.nodePort</code></td>
<td>string</td>
<td><code>30001</code></td>
<td>Node port for GMS service when using NodePort service type.</td>
</tr>
<tr>
<td><code>global.datahub.timezone</code></td>
<td>string</td>
<td><code>UTC</code></td>
<td>Timezone for scheduled tasks and cron jobs.</td>
</tr>
<tr>
<td><code>global.datahub.frontend.validateSignUpEmail</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable email validation for user sign-up process.</td>
</tr>
<tr>
<td><code>global.datahub.monitoring.enablePrometheus</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable Prometheus metrics collection for monitoring.</td>
</tr>
<tr>
<td><code>global.datahub.monitoring.portName</code></td>
<td>string</td>
<td><code>jmx</code></td>
<td>Custom name for the monitoring port.</td>
</tr>
<tr>
<td><code>global.datahub.monitoring.metricsMode</code></td>
<td>string</td>
<td><code>legacy</code></td>
<td>Prometheus scrape layout for JMX workloads (GMS, frontend, MAE/MCE consumers). Set only via this global key; there are no per-workload overrides. <code>legacy</code>: JMX on <code>jmxPort</code>; GMS Spring actuator on the main HTTP service port only. <code>jmx_and_actuator</code>: JMX exporter scrape uses <code>jmxExporter.metricsPath</code> on <code>jmxPort</code>; <code>/actuator/prometheus</code> is exposed on <code>actuatorPrometheusPort</code>. <code>actuator_only</code>: no JMX sidecar scrape port; actuator only on <code>actuatorPrometheusPort</code>. <code>actuatorPrometheusPort</code> is not derived from <code>jmxPort</code>.</td>
</tr>
<tr>
<td><code>global.datahub.monitoring.jmxPort</code></td>
<td>integer</td>
<td><code>4318</code></td>
<td>Base port for JMX metrics (<code>legacy</code> and <code>jmx_and_actuator</code>). Configure <code>actuatorPrometheusPort</code> separately for the Spring actuator listener when <code>metricsMode</code> is <code>jmx_and_actuator</code> or <code>actuator_only</code>.</td>
</tr>
<tr>
<td><code>global.datahub.monitoring.actuatorPrometheusPort</code></td>
<td>integer</td>
<td><code>4319</code></td>
<td>Dedicated port for <code>/actuator/prometheus</code> when <code>metricsMode</code> is <code>jmx_and_actuator</code> or <code>actuator_only</code>. Independent of <code>jmxPort</code> (not computed as <code>jmxPort + 1</code>).</td>
</tr>
<tr>
<td><code>global.datahub.monitoring.jmxExporter.metricsPath</code></td>
<td>string</td>
<td><code>/metrics</code></td>
<td>HTTP path for the JMX exporter sidecar scrape target (ServiceMonitor and pod annotations where applicable).</td>
</tr>
<tr>
<td><code>global.datahub.mae_consumer.port</code></td>
<td>string</td>
<td><code>9091</code></td>
<td>Port for MAE consumer service.</td>
</tr>
<tr>
<td><code>global.datahub.mae_consumer.nodePort</code></td>
<td>string</td>
<td><code>30002</code></td>
<td>Node port for MAE consumer service when using NodePort service type.</td>
</tr>
<tr>
<td><code>global.datahub.appVersion</code></td>
<td>string</td>
<td><code>1.0.0</code></td>
<td>Application version identifier.</td>
</tr>
<tr>
<td><code>global.datahub.systemUpdate.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable system update processes including Elasticsearch index management.</td>
</tr>
<tr>
<td><code>global.datahub.systemUpdate.scaleDown.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>When true, the system-update job runs the Java-based Kubernetes scale-down step (KubernetesScaleDownStep), scaling selected deployments to zero and applying deployment env updates during upgrade. Available in v1.5.0. Automatically suppressed when <code>global.datahub.systemUpdate.zdu.enable</code> is true (v1.7+ default).</td>
</tr>
<tr>
<td><code>global.datahub.systemUpdate.zdu.preEnable</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Emit <code>ZDU_STAGE_10</code> on system-update (schema version index pre-enablement). Individual Elasticsearch upgrade flags can still override cascaded behavior.</td>
</tr>
<tr>
<td><code>global.datahub.systemUpdate.zdu.enable</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Emit <code>ZDU_STAGE_20</code> on system-update and GMS (v1.7+ default). Cascades incremental reindex, rollback dual-write, and aspect migration flags. Disables effective scale-down while enabled. Set <code>false</code> to opt out of ZDU and restore the scale-down upgrade path when <code>scaleDown.enabled</code> is true.</td>
</tr>
<tr>
<td><code>global.datahub.systemUpdate.consolidatedUpgrade</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>When <code>true</code>, the chart does not render the legacy <code>elasticsearchSetupJob</code>, <code>kafkaSetupJob</code>, <code>mysqlSetupJob</code>, or <code>postgresqlSetupJob</code> hooks; SQL and Elasticsearch setup stay under <code>datahubSystemUpdate.sql</code> / <code>datahubSystemUpdate.elasticsearch</code> and the system-update Job. IAM validation (<code>_iam-validation.tpl</code>) allows that layout when consolidated upgrade replaces those Jobs.</td>
</tr>
<tr>
<td><code>global.datahub.encryptionKey.secretRef</code></td>
<td>string</td>
<td><code>datahub-encryption-secrets</code></td>
<td>Kubernetes secret reference containing encryption key.</td>
</tr>
<tr>
<td><code>global.datahub.encryptionKey.secretKey</code></td>
<td>string</td>
<td><code>encryption_key_secret</code></td>
<td>Secret key for encryption key in the referenced secret.</td>
</tr>
<tr>
<td><code>global.datahub.encryptionKey.callerGuardMode</code></td>
<td>string</td>
<td><code>ENFORCE</code></td>
<td>Sets <code>SECRET_SERVICE_CALLER_GUARD_MODE</code> on GMS. <code>ENFORCE</code> (v1.7+ default) blocks browser sessions and user PATs from decrypting UI secrets via GraphQL; use <strong>datahub-actions</strong> with system client credentials for secret access. <code>AUDIT</code> logs but allows (staged rollout). <code>DISABLED</code> is break-glass only.</td>
</tr>
<tr>
<td><code>global.datahub.encryptionKey.provisionSecret.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable automatic provisioning of encryption key secret. When enabled, the secret is created via a pre-install/pre-upgrade hook (weight -5) so it exists before the system-update Job and GMS.</td>
</tr>
<tr>
<td><code>global.datahub.encryptionKey.provisionSecret.autoGenerate</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Automatically generate encryption key if not provided.</td>
</tr>
<tr>
<td><code>global.datahub.encryptionKey.provisionSecret.annotations</code></td>
<td>object</td>
<td><code>{}</code></td>
<td>Annotations for the provisioned encryption key secret.</td>
</tr>
<tr>
<td><code>global.datahub.i18n.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Sets <code>I18N_ENABLED</code> on GMS. v1.7+ defaults <strong>on</strong> so the UI follows the browser locale when translations exist. Set <code>false</code> for English-only. Users can still change language under Settings → Preferences when enabled.</td>
</tr>
<tr>
<td><code>global.datahub.managed_ingestion.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable managed ingestion capabilities.</td>
</tr>
<tr>
<td><code>global.datahub.managed_ingestion.defaultCliVersion</code></td>
<td>string</td>
<td><code>1.0.0</code></td>
<td>Default CLI version for managed ingestion.</td>
</tr>
<tr>
<td><code>global.datahub.metadata_service_authentication.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable metadata service authentication.</td>
</tr>
<tr>
<td><code>global.datahub.ai.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Deploy the <code>datahub-ai-service</code> subchart, which serves MCP at <code>&lt;frontend host&gt;/mcp</code>, and set the frontend's <code>DATAHUB_AI_SERVICE_URL</code>. Needs DataHub v1.10.0 or later, the first release with its image. While <code>false</code>, <code>/mcp</code> answers 404.</td>
</tr>
<tr>
<td><code>global.datahub.ai.serviceUrl</code></td>
<td>string</td>
<td><code></code></td>
<td>Where the frontend sends <code>/mcp</code>. Empty: <code>http://&lt;release&gt;-datahub-ai-service:9005</code>. Set it when <code>datahub-ai-service</code>'s <code>fullnameOverride</code>, <code>nameOverride</code> or <code>service.port</code> moves that Service; the chart refuses to render until then.</td>
</tr>
<tr>
<td><code>global.datahub.ai.mcpServer.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Turn on DataHub's built-in MCP server: sets GMS's <code>MCP_SERVER_ENABLED</code>, which serves <code>/mcp</code> and shows the MCP settings page and the Connect AI Tools home page module. Off by default; needs <code>global.datahub.ai.enabled</code>.</td>
</tr>
<tr>
<td><code>global.datahub.metadata_service_authentication.systemClientId</code></td>
<td>string</td>
<td><code>__datahub_system</code></td>
<td>System client ID for metadata service authentication.</td>
</tr>
<tr>
<td><code>global.datahub.metadata_service_authentication.systemClientSecret.secretRef</code></td>
<td>string</td>
<td><code>datahub-auth-secrets</code></td>
<td>Secret reference for system client secret.</td>
</tr>
<tr>
<td><code>global.datahub.metadata_service_authentication.systemClientSecret.secretKey</code></td>
<td>string</td>
<td><code>system_client_secret</code></td>
<td>Secret key for system client secret.</td>
</tr>
<tr>
<td><code>global.datahub.metadata_service_authentication.tokenService.signingKey.secretRef</code></td>
<td>string</td>
<td><code>datahub-auth-secrets</code></td>
<td>Secret reference for token service signing key.</td>
</tr>
<tr>
<td><code>global.datahub.metadata_service_authentication.tokenService.signingKey.secretKey</code></td>
<td>string</td>
<td><code>token_service_signing_key</code></td>
<td>Secret key for token service signing key.</td>
</tr>
<tr>
<td><code>global.datahub.metadata_service_authentication.tokenService.salt.secretRef</code></td>
<td>string</td>
<td><code>datahub-auth-secrets</code></td>
<td>Secret reference for token service salt.</td>
</tr>
<tr>
<td><code>global.datahub.metadata_service_authentication.tokenService.salt.secretKey</code></td>
<td>string</td>
<td><code>token_service_salt</code></td>
<td>Secret key for token service salt.</td>
</tr>
<tr>
<td><code>global.datahub.metadata_service_authentication.provisionSecrets.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable automatic provisioning of authentication secrets. When enabled, the secret is created via a pre-install/pre-upgrade hook (weight -5) so it exists before the system-update Job and other workloads that reference it.</td>
</tr>
<tr>
<td><code>global.datahub.metadata_service_authentication.provisionSecrets.autoGenerate</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Automatically generate authentication secrets if not provided.</td>
</tr>
<tr>
<td><code>global.datahub.metadata_service_authentication.provisionSecrets.annotations</code></td>
<td>object</td>
<td><code>{}</code></td>
<td>Optional annotations for the provisioned authentication secrets. The chart also adds <code>helm.sh/hook</code> and <code>helm.sh/hook-weight</code> so the secret is created before Jobs that use it.</td>
</tr>
<tr>
<td><code>global.datahub.alwaysEmitChangeLog</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Always emit metadata change log events even when no changes are detected. Used for Time Based Lineage.</td>
</tr>
<tr>
<td><code>global.datahub.enableGraphDiffMode</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable diff mode for graph writes, producing incremental relationship changes instead of wholesale deletions.</td>
</tr>
<tr>
<td><code>global.datahub.strictUrnValidation</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Enable stricter URN validation logic for metadata entities.</td>
</tr>
<tr>
<td><code>global.datahub.search_and_browse.show_search_v2</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Show the new search filters experience as of v0.10.5.</td>
</tr>
<tr>
<td><code>global.datahub.search_and_browse.show_browse_v2</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Show the new browse experience as of v0.10.5.</td>
</tr>
<tr>
<td><code>global.datahub.search_and_browse.backfill_browse_v2</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Run the backfill upgrade job that generates default browse paths for relevant entities.</td>
</tr>
<tr>
<td><code>global.datahub.metadataChangeProposal.consumer.batch.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Enable batch processing for metadata change proposal consumers.</td>
</tr>
<tr>
<td><code>global.datahub.mcp.throttle.mceConsumer.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Enable throttling for MCE consumer processing.</td>
</tr>
<tr>
<td><code>global.datahub.mcp.throttle.apiRequests.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Enable throttling for API requests.</td>
</tr>
<tr>
<td><code>global.datahub.mcp.throttle.versioned.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable throttling for versioned metadata change log processing.</td>
</tr>
<tr>
<td><code>global.datahub.mcp.throttle.timeseries.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Enable throttling for timeseries metadata change log processing.</td>
</tr>
<tr>
<td><code>global.datahub.entityVersioning.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Enable entity versioning capabilities.</td>
</tr>
<tr>
<td><code>global.datahub.preProcessHooksUIEnabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>GMS GraphQL fast path for UI-sourced index updates. Applied to GMS and MAE. Helm refuses to install if this and <code>reProcessUIEventHooks</code> are both false.</td>
</tr>
<tr>
<td><code>global.datahub.reProcessUIEventHooks</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Reprocess UI events in MAE (embedded GMS or standalone). Not required when preprocess is enabled. Helm refuses to install if this and <code>preProcessHooksUIEnabled</code> are both false.</td>
</tr>
</tbody>
</table>

## datahub-gms Subchart Values

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>datahub-gms.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable GMS (General Metadata Service) deployment.</td>
</tr>
<tr>
<td><code>datahub-gms.image.repository</code></td>
<td>string</td>
<td><code>acryldata/datahub-gms</code></td>
<td>Docker image repository for GMS service.</td>
</tr>
<tr>
<td><code>datahub-gms.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag for GMS service. Defaults to global.datahub.version if not specified.</td>
</tr>
<tr>
<td><code>datahub-gms.resources.limits.memory</code></td>
<td>string</td>
<td><code>2Gi</code></td>
<td>Memory limit for GMS pods.</td>
</tr>
<tr>
<td><code>datahub-gms.resources.requests.cpu</code></td>
<td>string</td>
<td><code>100m</code></td>
<td>CPU request for GMS pods.</td>
</tr>
<tr>
<td><code>datahub-gms.resources.requests.memory</code></td>
<td>string</td>
<td><code>1Gi</code></td>
<td>Memory request for GMS pods.</td>
</tr>
<tr>
<td><code>datahub-gms.livenessProbe.initialDelaySeconds</code></td>
<td>integer</td>
<td><code>60</code></td>
<td>Initial delay before starting liveness probe checks.</td>
</tr>
<tr>
<td><code>datahub-gms.livenessProbe.periodSeconds</code></td>
<td>integer</td>
<td><code>30</code></td>
<td>How often to perform liveness probe checks.</td>
</tr>
<tr>
<td><code>datahub-gms.livenessProbe.failureThreshold</code></td>
<td>integer</td>
<td><code>8</code></td>
<td>Number of consecutive failures before restarting the pod.</td>
</tr>
<tr>
<td><code>datahub-gms.livenessProbe.timeoutSeconds</code></td>
<td>integer</td>
<td><code>1</code></td>
<td>Number of seconds after which the liveness probe times out.</td>
</tr>
<tr>
<td><code>datahub-gms.readinessProbe.initialDelaySeconds</code></td>
<td>integer</td>
<td><code>120</code></td>
<td>Initial delay before starting readiness probe checks.</td>
</tr>
<tr>
<td><code>datahub-gms.readinessProbe.periodSeconds</code></td>
<td>integer</td>
<td><code>30</code></td>
<td>How often to perform readiness probe checks.</td>
</tr>
<tr>
<td><code>datahub-gms.readinessProbe.failureThreshold</code></td>
<td>integer</td>
<td><code>8</code></td>
<td>Number of consecutive failures before marking pod as not ready.</td>
</tr>
<tr>
<td><code>datahub-gms.readinessProbe.timeoutSeconds</code></td>
<td>integer</td>
<td><code>1</code></td>
<td>Number of seconds after which the readiness probe times out.</td>
</tr>
<tr>
<td><code>datahub-gms.theme_v2.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable theme V2 for GMS service.</td>
</tr>
<tr>
<td><code>datahub-gms.theme_v2.default</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Set theme V2 as default for GMS service.</td>
</tr>
<tr>
<td><code>datahub-gms.theme_v2.toggeable</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Allow toggling theme V2 (Acryl only). Chart default is <code>false</code> (V2-only) as of v1.7.</td>
</tr>
<tr>
<td><code>datahub-gms.service.type</code></td>
<td>string</td>
<td><code>LoadBalancer</code></td>
<td>Service type for GMS (LoadBalancer, ClusterIP, or NodePort).</td>
</tr>
<tr>
<td><code>datahub-gms.sql.datasource.username</code></td>
<td>string</td>
<td><code>gms-login</code></td>
<td>GMS-specific SQL login username.</td>
</tr>
<tr>
<td><code>datahub-gms.sql.datasource.password.secretRef</code></td>
<td>string</td>
<td><code>gms-secret</code></td>
<td>Secret reference for GMS-specific SQL password.</td>
</tr>
<tr>
<td><code>datahub-gms.sql.datasource.password.secretKey</code></td>
<td>string</td>
<td><code>gms-password</code></td>
<td>Secret key for GMS-specific SQL password.</td>
</tr>
<tr>
<td><code>datahub-gms.terminationGracePeriodSeconds</code></td>
<td>integer</td>
<td><code>120</code></td>
</tr>
<tr>
<td colspan="3">Termination grace period in seconds. Aligns with AWS spot instance SIGKILL window (2 mins) for consistent behavior across rolling deploys and spot terminations</td>
</tr>
<tr>
<td><code>datahub-gms.serverShutdownMode</code></td>
<td>string</td>
<td><code>immediate</code></td>
</tr>
<tr>
<td colspan="3">Server shutdown mode: <code>immediate</code> (default) or <code>graceful</code>. Set to <code>graceful</code> to enable graceful shutdown with connection draining</td>
</tr>
<tr>
<td><code>datahub-gms.springShutdownLifeCycleTime</code></td>
<td>string</td>
<td><code>65s</code></td>
</tr>
<tr>
<td colspan="3">Duration for Spring lifecycle shutdown phase. Must be less than terminationGracePeriodSeconds (default 120s). Format: Xs (e.g., 65s)</td>
</tr>
</tbody>
</table>

## datahub-frontend Subchart Values

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>datahub-frontend.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable frontend deployment.</td>
</tr>
<tr>
<td><code>datahub-frontend.replicaCount</code></td>
<td>integer</td>
<td><code>1</code></td>
<td>Number of frontend replicas to deploy.</td>
</tr>
<tr>
<td><code>datahub-frontend.hpa.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Enable Horizontal Pod Autoscaler for automatic scaling.</td>
</tr>
<tr>
<td><code>datahub-frontend.hpa.minReplicas</code></td>
<td>integer</td>
<td><code>2</code></td>
<td>Minimum number of replicas when HPA is enabled.</td>
</tr>
<tr>
<td><code>datahub-frontend.hpa.maxReplicas</code></td>
<td>integer</td>
<td><code>3</code></td>
<td>Maximum number of replicas when HPA is enabled.</td>
</tr>
<tr>
<td><code>datahub-frontend.hpa.targetCPUUtilizationPercentage</code></td>
<td>integer</td>
<td><code>70</code></td>
<td>Target CPU utilization percentage for HPA scaling.</td>
</tr>
<tr>
<td><code>datahub-frontend.hpa.targetMemoryUtilizationPercentage</code></td>
<td>integer</td>
<td><code>70</code></td>
<td>Target memory utilization percentage for HPA scaling.</td>
</tr>
<tr>
<td><code>datahub-frontend.image.repository</code></td>
<td>string</td>
<td><code>acryldata/datahub-frontend-react</code></td>
<td>Docker image repository for frontend service.</td>
</tr>
<tr>
<td><code>datahub-frontend.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag for frontend service. Defaults to global.datahub.version if not specified.</td>
</tr>
<tr>
<td><code>datahub-frontend.resources.limits.memory</code></td>
<td>string</td>
<td><code>1400Mi</code></td>
<td>Memory limit for frontend pods.</td>
</tr>
<tr>
<td><code>datahub-frontend.resources.requests.cpu</code></td>
<td>string</td>
<td><code>100m</code></td>
<td>CPU request for frontend pods.</td>
</tr>
<tr>
<td><code>datahub-frontend.resources.requests.memory</code></td>
<td>string</td>
<td><code>512Mi</code></td>
<td>Memory request for frontend pods.</td>
</tr>
<tr>
<td><code>datahub-frontend.ingress.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Enable ingress for frontend service.</td>
</tr>
<tr>
<td><code>datahub-frontend.ingress.className</code></td>
<td>string</td>
<td><code></code></td>
<td>Ingress class name for frontend ingress.</td>
</tr>
<tr>
<td><code>datahub-frontend.ingress.hosts</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Host configurations for frontend ingress.</td>
</tr>
<tr>
<td><code>datahub-frontend.ingress.tls</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>TLS configuration for frontend ingress.</td>
</tr>
<tr>
<td><code>datahub-frontend.ingress.httproute.rules[].timeouts</code></td>
<td>object</td>
<td><code></code></td>
<td>Gateway API timeouts (<code>request</code>, <code>backendRequest</code>) for the rule. Give a <code>/mcp</code> rule at least 600s; MCP responses stream and a tool call may run for minutes.</td>
</tr>
<tr>
<td><code>datahub-frontend.aiProxy.timeoutSeconds</code></td>
<td>integer</td>
<td><code></code></td>
<td>Longest wait for datahub-ai-service's response headers on <code>/mcp</code> (<code>DATAHUB_AI_PROXY_TIMEOUT_SECONDS</code>). Empty: 600.</td>
</tr>
<tr>
<td><code>datahub-frontend.aiProxy.streamIdleTimeoutSeconds</code></td>
<td>integer</td>
<td><code></code></td>
<td>A streamed <code>/mcp</code> response that sends nothing for this long is closed (<code>DATAHUB_AI_PROXY_STREAM_IDLE_TIMEOUT_SECONDS</code>). Empty: 600.</td>
</tr>
<tr>
<td><code>datahub-frontend.aiProxy.maxInFlight</code></td>
<td>integer</td>
<td><code></code></td>
<td>Concurrent <code>/mcp</code> calls per frontend pod, separate from the UI's limit (<code>DATAHUB_AI_PROXY_MAX_IN_FLIGHT</code>). Empty: 128.</td>
</tr>
<tr>
<td><code>datahub-frontend.defaultUserCredentials.randomAdminPassword</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Generate random admin password for default users.</td>
</tr>
<tr>
<td><code>datahub-frontend.defaultUserCredentials.manualValues</code></td>
<td>string</td>
<td><code></code></td>
<td>Manual password values for default users.</td>
</tr>
<tr>
<td><code>datahub-frontend.service.type</code></td>
<td>string</td>
<td><code>LoadBalancer</code></td>
<td>Service type for frontend (LoadBalancer, ClusterIP, or NodePort).</td>
</tr>
<tr>
<td><code>datahub-frontend.service.extraLabels</code></td>
<td>object</td>
<td><code>{}</code></td>
<td>Extra labels for frontend service.</td>
</tr>
<tr>
<td><code>datahub-frontend.terminationGracePeriodSeconds</code></td>
<td>integer</td>
<td><code>120</code></td>
</tr>
<tr>
<td colspan="3">Termination grace period in seconds. Aligns with AWS spot instance SIGKILL window (2 mins) for consistent behavior across rolling deploys and spot terminations</td>
</tr>
<tr>
<td><code>datahub-frontend.gracefulshutdownEnabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
</tr>
<tr>
<td colspan="3">Enable graceful shutdown with connection draining for frontend pod termination</td>
</tr>
<tr>
<td><code>datahub-frontend.beforeServiceUnbindTimeout</code></td>
<td>string</td>
<td><code>5s</code></td>
</tr>
<tr>
<td colspan="3">Max time for the readiness flag flip (Pekko before-service-unbind phase). preStop + beforeServiceUnbindTimeout + serviceRequestDoneTimeout + serviceStopTimeout must stay under terminationGracePeriodSeconds, which counts from before preStop. Format: Xs (e.g., 5s)</td>
</tr>
<tr>
<td><code>datahub-frontend.serviceRequestDoneTimeout</code></td>
<td>string</td>
<td><code>55s</code></td>
</tr>
<tr>
<td colspan="3">Max time for Play to drain requests (Pekko service-requests-done phase). Must be greater than waitBeforeTermination + serverTerminationTimeout. Play waits, then terminates for terminationTimeout minus 100ms, so an equal phase times out in silence. With gracefulshutdownEnabled false this phase is the drain after SIGTERM (previously 65s). Format: Xs (e.g., 55s)</td>
</tr>
<tr>
<td><code>datahub-frontend.waitBeforeTermination</code></td>
<td>string</td>
<td><code>20s</code></td>
</tr>
<tr>
<td colspan="3">Wait after Play unbinds before it terminates connections, so existing keep-alive connections and streamed (SSE) responses can finish. Applied only when gracefulshutdownEnabled is true. Format: Xs (e.g., 20s)</td>
</tr>
<tr>
<td><code>datahub-frontend.serverTerminationTimeout</code></td>
<td>string</td>
<td><code>30s</code></td>
</tr>
<tr>
<td colspan="3">Hard deadline for in-flight requests after waitBeforeTermination; new requests on existing connections then get 503 with Connection: close. Applied only when gracefulshutdownEnabled is true. Format: Xs (e.g., 30s)</td>
</tr>
<tr>
<td><code>datahub-frontend.serviceStopTimeout</code></td>
<td>string</td>
<td><code>10s</code></td>
</tr>
<tr>
<td colspan="3">Max time to close the GMS HTTP client (Pekko service-stop phase). Previously 15s. Format: Xs (e.g., 10s)</td>
</tr>
<tr>
<td><code>datahub-frontend.management.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Probe <code>GET /health/live</code> (liveness) and <code>GET /health/ready</code> (readiness) on the management listener instead of <code>GET /admin</code> on the Play port. Requires a frontend image that includes these paths (<a href="https://github.com/datahub-project/datahub/pull/20049">datahub#20049</a>). Leave disabled until that image is released. Probe timings are unchanged. Paths are not prefixed with <code>global.basePath.frontend</code>.</td>
</tr>
<tr>
<td><code>datahub-frontend.management.port</code></td>
<td>integer</td>
<td><code>4319</code></td>
<td>Container port named <code>management</code>. Sets <code>MANAGEMENT_SERVER_PORT</code>. Must equal <code>global.datahub.monitoring.actuatorPrometheusPort</code> when that listener is exposed, because <code>/health/*</code> and <code>/actuator/prometheus</code> share it. Must not equal the Play HTTP port.</td>
</tr>
</tbody>
</table>

## acryl-datahub-actions Subchart Values

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>acryl-datahub-actions.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable DataHub actions deployment.</td>
</tr>
<tr>
<td><code>acryl-datahub-actions.image.repository</code></td>
<td>string</td>
<td><code>acryldata/datahub-actions</code></td>
<td>Docker image repository for actions service.</td>
</tr>
<tr>
<td><code>acryl-datahub-actions.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag for actions service. Defaults to global.datahub.version if not specified.</td>
</tr>
<tr>
<td><code>acryl-datahub-actions.ingestionSecretFiles.name</code></td>
<td>string</td>
<td><code></code></td>
<td>Kubernetes secret name to mount as volume for ingestion secret files.</td>
</tr>
<tr>
<td><code>acryl-datahub-actions.ingestionSecretFiles.defaultMode</code></td>
<td>string</td>
<td><code>0444</code></td>
<td>Default file mode for mounted secret files.</td>
</tr>
<tr>
<td><code>acryl-datahub-actions.resources.limits.memory</code></td>
<td>string</td>
<td><code>512Mi</code></td>
<td>Memory limit for actions pods.</td>
</tr>
<tr>
<td><code>acryl-datahub-actions.resources.requests.cpu</code></td>
<td>string</td>
<td><code>300m</code></td>
<td>CPU request for actions pods.</td>
</tr>
<tr>
<td><code>acryl-datahub-actions.resources.requests.memory</code></td>
<td>string</td>
<td><code>256Mi</code></td>
<td>Memory request for actions pods.</td>
</tr>
</tbody>
</table>

## datahub-ai-service Subchart Values

Serves MCP at <code>&lt;frontend host&gt;/mcp</code> through the frontend. Switched by <code>global.datahub.ai.enabled</code>. See the chart README, section "MCP server (datahub-ai-service)", for proxy timeouts and NetworkPolicy.

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>datahub-ai-service.image.repository</code></td>
<td>string</td>
<td><code>acryldata/datahub-ai-service</code></td>
<td>Docker image repository.</td>
</tr>
<tr>
<td><code>datahub-ai-service.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag. Defaults to <code>global.datahub.version</code>.</td>
</tr>
<tr>
<td><code>datahub-ai-service.replicaCount</code></td>
<td>integer</td>
<td><code>1</code></td>
<td>Replicas when the HPA is off.</td>
</tr>
<tr>
<td><code>datahub-ai-service.mcp.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Serve MCP at <code>/mcp</code> (<code>DATAHUB_AI_MCP_ENABLED</code>).</td>
</tr>
<tr>
<td><code>datahub-ai-service.mcp.responseMode</code></td>
<td>string</td>
<td><code>sse</code></td>
<td><code>sse</code> streams each response; <code>json</code> returns one body, for proxies that can't stream (<code>DATAHUB_AI_MCP_RESPONSE_MODE</code>).</td>
</tr>
<tr>
<td><code>datahub-ai-service.mcp.mutationsOverride</code></td>
<td>boolean</td>
<td><code></code></td>
<td>Unset keeps the service's default. <code>false</code> turns off the MCP tools that change metadata (<code>TOOLS_IS_MUTATION_ENABLED=false</code>).</td>
</tr>
<tr>
<td><code>datahub-ai-service.gmsUrl</code></td>
<td>string</td>
<td><code></code></td>
<td>GMS base URL (<code>DATAHUB_GMS_URL</code>). Empty: built from <code>global.datahub.gms</code> (host defaults to <code>&lt;release&gt;-datahub-gms</code>) plus <code>global.basePath.gms</code> when base paths are on. The chart refuses to render when GMS's Service is named or numbered otherwise and neither this nor <code>global.datahub.gms.host</code>/<code>port</code> says so.</td>
</tr>
<tr>
<td><code>datahub-ai-service.authMode</code></td>
<td>string</td>
<td><code>auto</code></td>
<td><code>auto</code> follows GMS; <code>required</code> serves <code>/mcp</code> only while GMS auth is on (<code>DATAHUB_AI_AUTH_MODE</code>).</td>
</tr>
<tr>
<td><code>datahub-ai-service.tokenCacheTtlSeconds</code></td>
<td>number</td>
<td><code>300</code></td>
<td>How long a verified token is trusted before GMS checks it again (<code>DATAHUB_MCP_TOKEN_CACHE_TTL_SECONDS</code>). A revoked token keeps working on <code>/mcp</code> for up to this long.</td>
</tr>
<tr>
<td><code>datahub-ai-service.gmsTimeoutSeconds</code></td>
<td>number</td>
<td><code></code></td>
<td>Timeout for each request to GMS (<code>DATAHUB_AI_GMS_TIMEOUT_SECONDS</code>). Empty: 30.</td>
</tr>
<tr>
<td><code>datahub-ai-service.toolTimeLimitSeconds</code></td>
<td>number</td>
<td><code></code></td>
<td>How long one tool call may keep calling GMS (<code>DATAHUB_AI_TOOL_TIME_LIMIT_SECONDS</code>). Empty: 300.</td>
</tr>
<tr>
<td><code>datahub-ai-service.allowedHosts</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Hosts <code>/mcp</code> answers while GMS auth is off (<code>DATAHUB_AI_ALLOWED_HOSTS</code>). Empty: the frontend's Ingress hosts and HTTPRoute hostnames (wildcards skipped) plus localhost, read at start.</td>
</tr>
<tr>
<td><code>datahub-ai-service.allowedOrigins</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Origins <code>/mcp</code> accepts while GMS auth is off (<code>DATAHUB_AI_ALLOWED_ORIGINS</code>). Empty: the same hostnames over http and https.</td>
</tr>
<tr>
<td><code>datahub-ai-service.trustedProxies</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Peers (IPs, CIDRs or hostnames) whose <code>X-Forwarded-Host</code> is believed (<code>DATAHUB_AI_TRUSTED_PROXIES</code>). Empty: <code>&lt;release&gt;-datahub-frontend-headless</code>, which resolves to the frontend pods. The chart refuses to render when the frontend's overrides rename it and this is empty.</td>
</tr>
<tr>
<td><code>datahub-ai-service.telemetry.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Anonymous DataHub SDK telemetry (<code>DATAHUB_TELEMETRY_ENABLED</code>), opt-out as in the rest of DataHub: <code>false</code> turns it off. With the NetworkPolicy on, its egress is denied unless allowed in <code>networkPolicy.telemetry.to</code>; the ping is sent in the background, so that never delays a tool call.</td>
</tr>
<tr>
<td><code>datahub-ai-service.usageEvents.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Record MCP tool calls as DataHub usage events (<code>DATAHUB_AI_USAGE_EVENTS_ENABLED</code>).</td>
</tr>
<tr>
<td><code>datahub-ai-service.metrics.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Serve Prometheus metrics at <code>/metrics</code> on the service port (<code>DATAHUB_AI_METRICS_ENABLED</code>).</td>
</tr>
<tr>
<td><code>datahub-ai-service.extraEnvs</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Extra environment variables.</td>
</tr>
<tr>
<td><code>datahub-ai-service.resources</code></td>
<td>object</td>
<td><code>{&quot;limits&quot;:{&quot;memory&quot;:&quot;1Gi&quot;},&quot;requests&quot;:{&quot;cpu&quot;:&quot;100m&quot;,&quot;memory&quot;:&quot;256Mi&quot;}}</code></td>
<td>Container resources.</td>
</tr>
<tr>
<td><code>datahub-ai-service.podSecurityContext</code></td>
<td>object</td>
<td><code>runAsNonRoot, uid/gid 1000, RuntimeDefault seccomp</code></td>
<td>Pod security context.</td>
</tr>
<tr>
<td><code>datahub-ai-service.securityContext</code></td>
<td>object</td>
<td><code>runAsNonRoot, readOnlyRootFilesystem, drop ALL</code></td>
<td>Container security context. <code>/tmp</code> is an <code>emptyDir</code>.</td>
</tr>
<tr>
<td><code>datahub-ai-service.terminationGracePeriodSeconds</code></td>
<td>integer</td>
<td><code>60</code></td>
<td>Time for in-flight calls to finish on shutdown, after a 10s <code>preStop</code> sleep.</td>
</tr>
<tr>
<td><code>datahub-ai-service.service.type</code></td>
<td>string</td>
<td><code>ClusterIP</code></td>
<td>Service type.</td>
</tr>
<tr>
<td><code>datahub-ai-service.service.port</code></td>
<td>integer</td>
<td><code>9005</code></td>
<td>Service port.</td>
</tr>
<tr>
<td><code>datahub-ai-service.podDisruptionBudget.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Create a PodDisruptionBudget with <code>maxUnavailable: 1</code> (or set <code>minAvailable</code>).</td>
</tr>
<tr>
<td><code>datahub-ai-service.hpa.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Create a HorizontalPodAutoscaler (<code>minReplicas</code> 2, <code>maxReplicas</code> 4, CPU 70%, memory 80%).</td>
</tr>
<tr>
<td><code>datahub-ai-service.serviceMonitor.create</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Create a ServiceMonitor for <code>serviceMonitor.path</code> (<code>/metrics</code>; needs <code>metrics.enabled</code>). Needs <code>global.datahub.monitoring.enablePrometheus</code>.</td>
</tr>
<tr>
<td><code>datahub-ai-service.networkPolicy.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Create a NetworkPolicy: ingress from the frontend only; egress to GMS and cluster DNS only.</td>
</tr>
<tr>
<td><code>datahub-ai-service.networkPolicy.frontendPodSelector</code></td>
<td>object</td>
<td><code>{}</code></td>
<td>Pods allowed to call the service. Empty: the release's <code>datahub-frontend</code> pods.</td>
</tr>
<tr>
<td><code>datahub-ai-service.networkPolicy.gms.to</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>GMS egress peers. Empty: the release's <code>datahub-gms</code> pods. Set when <code>gmsUrl</code> points outside the release.</td>
</tr>
<tr>
<td><code>datahub-ai-service.networkPolicy.gms.ports</code></td>
<td>array</td>
<td><code>[{&quot;port&quot;:8080,&quot;protocol&quot;:&quot;TCP&quot;}]</code></td>
<td>GMS container ports.</td>
</tr>
<tr>
<td><code>datahub-ai-service.networkPolicy.dns.to</code></td>
<td>array</td>
<td><code>kube-system, k8s-app: kube-dns</code></td>
<td>DNS egress peers. Override for NodeLocal DNSCache.</td>
</tr>
<tr>
<td><code>datahub-ai-service.networkPolicy.dns.ports</code></td>
<td>array</td>
<td><code>UDP and TCP 53</code></td>
<td>DNS ports.</td>
</tr>
<tr>
<td><code>datahub-ai-service.networkPolicy.prometheus.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Allow scrapes on the service port from <code>networkPolicy.prometheus.from</code> (required when enabled).</td>
</tr>
<tr>
<td><code>datahub-ai-service.networkPolicy.telemetry.to</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Telemetry egress peers, used only with <code>telemetry.enabled</code>. Nothing is allowed unless listed.</td>
</tr>
<tr>
<td><code>datahub-ai-service.networkPolicy.extraIngress</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Further ingress rules.</td>
</tr>
<tr>
<td><code>datahub-ai-service.networkPolicy.extraEgress</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Further egress rules.</td>
</tr>
</tbody>
</table>

## datahub-mae-consumer Subchart Values

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>datahub-mae-consumer.image.repository</code></td>
<td>string</td>
<td><code>acryldata/datahub-mae-consumer</code></td>
<td>Docker image repository for MAE consumer service.</td>
</tr>
<tr>
<td><code>datahub-mae-consumer.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag for MAE consumer service. Defaults to global.datahub.version if not specified.</td>
</tr>
<tr>
<td><code>datahub-mae-consumer.resources.limits.memory</code></td>
<td>string</td>
<td><code>1536Mi</code></td>
<td>Memory limit for MAE consumer pods.</td>
</tr>
<tr>
<td><code>datahub-mae-consumer.resources.requests.cpu</code></td>
<td>string</td>
<td><code>100m</code></td>
<td>CPU request for MAE consumer pods.</td>
</tr>
<tr>
<td><code>datahub-mae-consumer.resources.requests.memory</code></td>
<td>string</td>
<td><code>256Mi</code></td>
<td>Memory request for MAE consumer pods.</td>
</tr>
</tbody>
</table>

## datahub-mce-consumer Subchart Values

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>datahub-mce-consumer.image.repository</code></td>
<td>string</td>
<td><code>acryldata/datahub-mce-consumer</code></td>
<td>Docker image repository for MCE consumer service.</td>
</tr>
<tr>
<td><code>datahub-mce-consumer.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag for MCE consumer service. Defaults to global.datahub.version if not specified.</td>
</tr>
<tr>
<td><code>datahub-mce-consumer.resources.limits.memory</code></td>
<td>string</td>
<td><code>1536Mi</code></td>
<td>Memory limit for MCE consumer pods.</td>
</tr>
<tr>
<td><code>datahub-mce-consumer.resources.requests.cpu</code></td>
<td>string</td>
<td><code>100m</code></td>
<td>CPU request for MCE consumer pods.</td>
</tr>
<tr>
<td><code>datahub-mce-consumer.resources.requests.memory</code></td>
<td>string</td>
<td><code>256Mi</code></td>
<td>Memory request for MCE consumer pods.</td>
</tr>
</tbody>
</table>

## datahub-ingestion-cron Subchart Values

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>datahub-ingestion-cron.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Enable ingestion cron job deployment.</td>
</tr>
<tr>
<td><code>datahub-ingestion-cron.image.repository</code></td>
<td>string</td>
<td><code>acryldata/datahub-ingestion</code></td>
<td>Docker image repository for ingestion cron job.</td>
</tr>
<tr>
<td><code>datahub-ingestion-cron.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag for ingestion cron job. Defaults to global.datahub.version if not specified.</td>
</tr>
</tbody>
</table>

## Setup Jobs Configuration

### elasticsearchSetupJob

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>elasticsearchSetupJob.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable Elasticsearch setup job.</td>
</tr>
<tr>
<td><code>elasticsearchSetupJob.image.repository</code></td>
<td>string</td>
<td><code>acryldata/datahub-elasticsearch-setup</code></td>
<td>Docker image repository for Elasticsearch setup job.</td>
</tr>
<tr>
<td><code>elasticsearchSetupJob.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag for Elasticsearch setup job. Defaults to global.datahub.version if not specified.</td>
</tr>
<tr>
<td><code>elasticsearchSetupJob.resources.limits.cpu</code></td>
<td>string</td>
<td><code>500m</code></td>
<td>CPU limit for Elasticsearch setup job.</td>
</tr>
<tr>
<td><code>elasticsearchSetupJob.resources.limits.memory</code></td>
<td>string</td>
<td><code>512Mi</code></td>
<td>Memory limit for Elasticsearch setup job.</td>
</tr>
<tr>
<td><code>elasticsearchSetupJob.resources.requests.cpu</code></td>
<td>string</td>
<td><code>300m</code></td>
<td>CPU request for Elasticsearch setup job.</td>
</tr>
<tr>
<td><code>elasticsearchSetupJob.resources.requests.memory</code></td>
<td>string</td>
<td><code>256Mi</code></td>
<td>Memory request for Elasticsearch setup job.</td>
</tr>
<tr>
<td><code>elasticsearchSetupJob.extraEnvs</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Extra environment variables for Elasticsearch setup job.</td>
</tr>
<tr>
<td><code>elasticsearchSetupJob.extraSidecars</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Extra sidecar containers for Elasticsearch setup job.</td>
</tr>
</tbody>
</table>

### kafkaSetupJob

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>kafkaSetupJob.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable Kafka setup job.</td>
</tr>
<tr>
<td><code>kafkaSetupJob.image.repository</code></td>
<td>string</td>
<td><code>acryldata/datahub-kafka-setup</code></td>
<td>Docker image repository for Kafka setup job.</td>
</tr>
<tr>
<td><code>kafkaSetupJob.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag for Kafka setup job. Defaults to global.datahub.version if not specified.</td>
</tr>
<tr>
<td><code>kafkaSetupJob.resources.limits.cpu</code></td>
<td>string</td>
<td><code>500m</code></td>
<td>CPU limit for Kafka setup job.</td>
</tr>
<tr>
<td><code>kafkaSetupJob.resources.limits.memory</code></td>
<td>string</td>
<td><code>1024Mi</code></td>
<td>Memory limit for Kafka setup job.</td>
</tr>
<tr>
<td><code>kafkaSetupJob.resources.requests.cpu</code></td>
<td>string</td>
<td><code>300m</code></td>
<td>CPU request for Kafka setup job.</td>
</tr>
<tr>
<td><code>kafkaSetupJob.resources.requests.memory</code></td>
<td>string</td>
<td><code>768Mi</code></td>
<td>Memory request for Kafka setup job.</td>
</tr>
<tr>
<td><code>kafkaSetupJob.extraSidecars</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Extra sidecar containers for Kafka setup job.</td>
</tr>
</tbody>
</table>

### mysqlSetupJob

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>mysqlSetupJob.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable MySQL setup job.</td>
</tr>
<tr>
<td><code>mysqlSetupJob.image.repository</code></td>
<td>string</td>
<td><code>acryldata/datahub-mysql-setup</code></td>
<td>Docker image repository for MySQL setup job.</td>
</tr>
<tr>
<td><code>mysqlSetupJob.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag for MySQL setup job. Defaults to global.datahub.version if not specified.</td>
</tr>
<tr>
<td><code>mysqlSetupJob.resources.limits.cpu</code></td>
<td>string</td>
<td><code>500m</code></td>
<td>CPU limit for MySQL setup job.</td>
</tr>
<tr>
<td><code>mysqlSetupJob.resources.limits.memory</code></td>
<td>string</td>
<td><code>512Mi</code></td>
<td>Memory limit for MySQL setup job.</td>
</tr>
<tr>
<td><code>mysqlSetupJob.resources.requests.cpu</code></td>
<td>string</td>
<td><code>300m</code></td>
<td>CPU request for MySQL setup job.</td>
</tr>
<tr>
<td><code>mysqlSetupJob.resources.requests.memory</code></td>
<td>string</td>
<td><code>256Mi</code></td>
<td>Memory request for MySQL setup job.</td>
</tr>
<tr>
<td><code>mysqlSetupJob.username</code></td>
<td>string</td>
<td><code>mysqlSetupJob-login</code></td>
<td>MySQL setup job specific username.</td>
</tr>
<tr>
<td><code>mysqlSetupJob.password.secretRef</code></td>
<td>string</td>
<td><code>mysqlSetupJob-secret</code></td>
<td>Secret reference for MySQL setup job password.</td>
</tr>
<tr>
<td><code>mysqlSetupJob.password.secretKey</code></td>
<td>string</td>
<td><code>mysqlSetupJob-password</code></td>
<td>Secret key for MySQL setup job password.</td>
</tr>
<tr>
<td><code>mysqlSetupJob.extraSidecars</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Extra sidecar containers for MySQL setup job.</td>
</tr>
</tbody>
</table>

### postgresqlSetupJob

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>postgresqlSetupJob.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Enable PostgreSQL setup job.</td>
</tr>
<tr>
<td><code>postgresqlSetupJob.image.repository</code></td>
<td>string</td>
<td><code>acryldata/datahub-postgres-setup</code></td>
<td>Docker image repository for PostgreSQL setup job.</td>
</tr>
<tr>
<td><code>postgresqlSetupJob.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag for PostgreSQL setup job. Defaults to global.datahub.version if not specified.</td>
</tr>
<tr>
<td><code>postgresqlSetupJob.resources.limits.cpu</code></td>
<td>string</td>
<td><code>500m</code></td>
<td>CPU limit for PostgreSQL setup job.</td>
</tr>
<tr>
<td><code>postgresqlSetupJob.resources.limits.memory</code></td>
<td>string</td>
<td><code>512Mi</code></td>
<td>Memory limit for PostgreSQL setup job.</td>
</tr>
<tr>
<td><code>postgresqlSetupJob.resources.requests.cpu</code></td>
<td>string</td>
<td><code>300m</code></td>
<td>CPU request for PostgreSQL setup job.</td>
</tr>
<tr>
<td><code>postgresqlSetupJob.resources.requests.memory</code></td>
<td>string</td>
<td><code>256Mi</code></td>
<td>Memory request for PostgreSQL setup job.</td>
</tr>
<tr>
<td><code>postgresqlSetupJob.username</code></td>
<td>string</td>
<td><code>postgresqlSetupJob-login</code></td>
<td>PostgreSQL setup job specific username.</td>
</tr>
<tr>
<td><code>postgresqlSetupJob.password.secretRef</code></td>
<td>string</td>
<td><code>postgresqlSetupJob-secret</code></td>
<td>Secret reference for PostgreSQL setup job password.</td>
</tr>
<tr>
<td><code>postgresqlSetupJob.password.secretKey</code></td>
<td>string</td>
<td><code>postgresqlSetupJob-password</code></td>
<td>Secret key for PostgreSQL setup job password.</td>
</tr>
<tr>
<td><code>postgresqlSetupJob.extraEnvs</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Extra environment variables for PostgreSQL setup job.</td>
</tr>
<tr>
<td><code>postgresqlSetupJob.extraSidecars</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Extra sidecar containers for PostgreSQL setup job.</td>
</tr>
</tbody>
</table>

## DataHub Upgrade Configuration

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>datahubUpgrade.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable DataHub upgrade job.</td>
</tr>
<tr>
<td><code>datahubUpgrade.image.repository</code></td>
<td>string</td>
<td><code>acryldata/datahub-upgrade</code></td>
<td>Docker image repository for upgrade job.</td>
</tr>
<tr>
<td><code>datahubUpgrade.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag for upgrade job. Defaults to global.datahub.version if not specified.</td>
</tr>
<tr>
<td><code>datahubUpgrade.batchSize</code></td>
<td>integer</td>
<td><code>1000</code></td>
<td>Batch size for upgrade processing.</td>
</tr>
<tr>
<td><code>datahubUpgrade.batchDelayMs</code></td>
<td>integer</td>
<td><code>100</code></td>
<td>Delay between batches in milliseconds.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.image.command</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Custom command for restore indices job.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.image.args</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Custom arguments for restore indices job.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.args.lePitEpochMs</code></td>
<td>string</td>
<td><code></code></td>
<td>Restore only rows with less than a certain epoch millisecond timestamp.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.args.gePitEpochMs</code></td>
<td>string</td>
<td><code></code></td>
<td>Restore only rows with greater than a certain epoch millisecond timestamp.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.args.lastUrn</code></td>
<td>string</td>
<td><code></code></td>
<td>Resume from a particular URN for urn-based pagination.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.args.lastAspect</code></td>
<td>string</td>
<td><code></code></td>
<td>Resume from a particular aspect for urn-based pagination.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.args.urnBasedPagination</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Use key-based paging strategy instead of offset-based.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.args.aspectNames</code></td>
<td>string</td>
<td><code></code></td>
<td>Comma-separated list of aspects to restore.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.args.urnLike</code></td>
<td>string</td>
<td><code></code></td>
<td>SQL LIKE pattern for URN matching.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.args.startingOffset</code></td>
<td>integer</td>
<td><code></code></td>
<td>Starting offset for default paging.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.args.numThreads</code></td>
<td>integer</td>
<td><code></code></td>
<td>Number of threads for processing pages.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.schedule</code></td>
<td>string</td>
<td><code>0 0 * * 0</code></td>
<td>Cron schedule for restore indices job.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.concurrencyPolicy</code></td>
<td>string</td>
<td><code>Allow</code></td>
<td>Concurrency policy for restore indices job.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.resources.limits.cpu</code></td>
<td>string</td>
<td><code>500m</code></td>
<td>CPU limit for restore indices job.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.resources.limits.memory</code></td>
<td>string</td>
<td><code>512Mi</code></td>
<td>Memory limit for restore indices job.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.resources.requests.cpu</code></td>
<td>string</td>
<td><code>300m</code></td>
<td>CPU request for restore indices job.</td>
</tr>
<tr>
<td><code>datahubUpgrade.restoreIndices.resources.requests.memory</code></td>
<td>string</td>
<td><code>256Mi</code></td>
<td>Memory request for restore indices job.</td>
</tr>
</tbody>
</table>

## DataHub System Update Configuration

System-update scale-down options and operator ServiceAccount/RBAC are available in v1.5.0. Legacy prerequisite SetupJobs are gated by <code>global.datahub.systemUpdate.consolidatedUpgrade</code> (see Global Values). Optional JDBC and IAM overrides under <code>datahubSystemUpdate.sql</code> / <code>datahubSystemUpdate.elasticsearch</code> apply to the system-update Job via helpers documented below under <code>datahub.upgrade.env</code>.

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>datahubSystemUpdate.image.repository</code></td>
<td>string</td>
<td><code>acryldata/datahub-upgrade</code></td>
<td>Docker image repository for system update job.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag for system update job. Defaults to global.datahub.version if not specified.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.nonblocking.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable non-blocking system update job.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.bootstrapMCPs.default.value_configs</code></td>
<td>array</td>
<td><code>["datahub.bootstrapMCPs.default.ingestion.version", "datahub.bootstrapMCPs.default.schedule.timezone"]</code></td>
<td>Default MCP value configurations.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.bootstrapMCPs.datahubGC.dailyCronWindow.startHour</code></td>
<td>integer</td>
<td><code>18</code></td>
<td>Start hour for daily cron window.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.bootstrapMCPs.datahubGC.dailyCronWindow.endHour</code></td>
<td>integer</td>
<td><code>5</code></td>
<td>End hour for daily cron window.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.bootstrapMCPs.datahubGC.values.cleanup_expired_tokens</code></td>
<td>string</td>
<td><code>false</code></td>
<td>Clean up expired tokens.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.bootstrapMCPs.datahubGC.values.truncate_indices</code></td>
<td>string</td>
<td><code>true</code></td>
<td>Truncate indices during cleanup.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.bootstrapMCPs.datahubGC.values.truncate_indices_retention_days</code></td>
<td>integer</td>
<td><code>30</code></td>
<td>Retention days for truncated indices.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.bootstrapMCPs.datahubGC.values.dataprocess_cleanup.retention_days</code></td>
<td>integer</td>
<td><code>30</code></td>
<td>Retention days for data process cleanup.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.bootstrapMCPs.datahubGC.values.dataprocess_cleanup.delete_empty_data_jobs</code></td>
<td>string</td>
<td><code>true</code></td>
<td>Delete empty data jobs during cleanup.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.bootstrapMCPs.datahubGC.values.dataprocess_cleanup.delete_empty_data_flows</code></td>
<td>string</td>
<td><code>true</code></td>
<td>Delete empty data flows during cleanup.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.bootstrapMCPs.datahubGC.values.dataprocess_cleanup.hard_delete_entities</code></td>
<td>string</td>
<td><code>false</code></td>
<td>Hard delete entities during cleanup.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.bootstrapMCPs.datahubGC.values.dataprocess_cleanup.keep_last_n</code></td>
<td>integer</td>
<td><code>10</code></td>
<td>Keep last N entities during cleanup.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.bootstrapMCPs.datahubGC.values.soft_deleted_entities_cleanup.retention_days</code></td>
<td>integer</td>
<td><code>30</code></td>
<td>Retention days for soft deleted entities cleanup.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.resources.limits.cpu</code></td>
<td>string</td>
<td><code>500m</code></td>
<td>CPU limit for system update job.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.resources.limits.memory</code></td>
<td>string</td>
<td><code>2Gi</code></td>
<td>Memory limit for system update job.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.resources.requests.cpu</code></td>
<td>string</td>
<td><code>300m</code></td>
<td>CPU request for system update job.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.resources.requests.memory</code></td>
<td>string</td>
<td><code>2Gi</code></td>
<td>Memory request for system update job.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.scaleDown.maxRetries</code></td>
<td>number</td>
<td><code>3</code></td>
<td>Max retries for the Kubernetes scale-down step. Available in v1.5.0.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.scaleDown.scaleDownDeploymentLabelSelectors</code></td>
<td>array</td>
<td><code>["app.kubernetes.io/name=datahub-mae-consumer", "app.kubernetes.io/name=datahub-mce-consumer"]</code></td>
<td>Label selectors for deployments to scale to zero during system update (e.g. MAE, MCE). Available in v1.5.0.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.scaleDown.deploymentEnvUpdates</code></td>
<td>array</td>
<td>—</td>
<td>Deployments that get env vars set when scaling down; state stores previous env per deployment for restore (e.g. GMS with consumers disabled). Available in v1.5.0.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.serviceAccount</code></td>
<td>object</td>
<td>—</td>
<td>ServiceAccount for the system-update job. When <code>global.datahub.systemUpdate.scaleDown.enabled</code> is true or this is set, the job uses an operator SA with RBAC for configmaps and KEDA scaledobjects. Available in v1.5.0.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.sql.iam</code></td>
<td>object</td>
<td><code>{}</code></td>
<td>SQL IAM override for system-update Jobs only. Omit <code>enabled</code> under <code>iam</code> to follow <code>global.sql.iam.enabled</code>; set <code>enabled: true|false</code> to override for this Job. Rendered via <code>datahub.sql.iam.env.systemUpdate</code> (with <code>datahub.sql.connection.env.systemUpdate</code> for <code>EBEAN_*</code>).</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.sql.username</code></td>
<td>string / object</td>
<td>—</td>
<td>Optional override for <code>EBEAN_DATASOURCE_USERNAME</code> on system-update Jobs (merged onto <code>global.sql.datasource</code>). Same shapes as <code>global.sql.datasource.username</code> (plain string or <code>secretRef</code>/<code>secretKey</code>). Host, URL, and driver always come from <code>global.sql.datasource</code>.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.sql.password</code></td>
<td>object</td>
<td>—</td>
<td>Optional override for <code>EBEAN_DATASOURCE_PASSWORD</code> on system-update Jobs (<code>value</code> and/or <code>secretRef</code>/<code>secretKey</code>). Not emitted when SQL IAM is effective for the Job.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.sql.setup.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable SQL setup within system-update job (<code>DATAHUB_SQL_SETUP_ENABLED</code>, …). Replaces the legacy <code>mysqlSetupJob</code> and <code>postgresqlSetupJob</code>. When <code>global.sql.iam.enabled=true</code>, IAM validation expects SQL setup via this job (see <code>_iam-validation.tpl</code>).</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.sql.setup.createTables</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Create DataHub tables (CREATE_TABLES env var).</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.sql.setup.createDatabase</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Create DataHub database (CREATE_DB env var).</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.sql.setup.createUser</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Create database user (CREATE_USER env var).</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.sql.setup.createUsername</code></td>
<td>string</td>
<td>-</td>
<td>Username for the new user being created (CREATE_USER_USERNAME env var). Defaults to <code>global.sql.datasource.username</code>.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.sql.setup.createPassword.value</code></td>
<td>string</td>
<td>-</td>
<td>Password value for the new user. Defaults to <code>global.sql.datasource.password.value</code>.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.sql.setup.createPassword.secretRef</code></td>
<td>string</td>
<td>-</td>
<td>Secret reference for the new user password. Defaults to <code>global.sql.datasource.password.secretRef</code>.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.sql.setup.createPassword.secretKey</code></td>
<td>string</td>
<td>-</td>
<td>Secret key for the new user password. Defaults to <code>global.sql.datasource.password.secretKey</code>.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.elasticsearch.iam</code></td>
<td>object</td>
<td><code>{}</code></td>
<td>OpenSearch/Elasticsearch IAM override for system-update Jobs only. Omit <code>enabled</code> under <code>iam</code> to follow <code>global.elasticsearch.iam.enabled</code>; set <code>enabled: true|false</code> to override for this Job. Rendered via <code>datahub.elasticsearch.iam.env.systemUpdate</code>.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.elasticsearch.setup.enabled</code></td>
<td>boolean</td>
<td><code>true</code></td>
<td>Enable Elasticsearch setup (BuildIndices) within system-update job. Replaces the legacy <code>elasticsearchSetupJob</code>.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.elasticsearch.setup.createUser</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Create Elasticsearch user (CREATE_USER_ES env var).</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.elasticsearch.setup.createUserIamRoleArn</code></td>
<td>string</td>
<td><code>""</code></td>
<td>IAM role ARN to map to the created user (CREATE_USER_ES_IAM_ROLE_ARN env var). Only used when <code>createUser=true</code>.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.elasticsearch.setup.createUsername</code></td>
<td>string</td>
<td>-</td>
<td>Username for the new Elasticsearch user (CREATE_USER_ES_USERNAME env var). Defaults to <code>global.elasticsearch.auth.username</code>.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.elasticsearch.setup.createPassword.value</code></td>
<td>string</td>
<td>-</td>
<td>Password value for the new Elasticsearch user. Defaults to <code>global.elasticsearch.auth.password.value</code>.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.elasticsearch.setup.createPassword.secretRef</code></td>
<td>string</td>
<td>-</td>
<td>Secret reference for the new Elasticsearch user password. Defaults to <code>global.elasticsearch.auth.password.secretRef</code>.</td>
</tr>
<tr>
<td><code>datahubSystemUpdate.elasticsearch.setup.createPassword.secretKey</code></td>
<td>string</td>
<td>-</td>
<td>Secret key for the new Elasticsearch user password. Defaults to <code>global.elasticsearch.auth.password.secretKey</code>.</td>
</tr>
</tbody>
</table>

### System-update upgrade environment (`datahub.upgrade.env`)

The named template `datahub.upgrade.env` renders shared environment variables for workloads that run **datahub-upgrade**, including the blocking and non-blocking **system-update** Jobs, the **restore-indices** CronJob template, and the **hourly system-update** CronJob template.

Templates are selected via optional context keys merged into the chart root (same pattern as optional Helm values):

| Key | Default helper | Purpose |
|-----|----------------|---------|
| `sqlConnTpl` | `datahub.sql.connection.env` | JDBC / `EBEAN_*` variables |
| `sqlIamTpl` | `datahub.sql.iam.env` | SQL IAM (`EBEAN_USE_IAM_AUTH`, …) when `global.sql.iam.enabled` |
| `esIamTpl` | `datahub.elasticsearch.iam.env` | OpenSearch IAM (`OPENSEARCH_USE_AWS_IAM_AUTH`, `AWS_REGION`, …) when effective |

The **system-update** Job passes `sqlConnTpl=datahub.sql.connection.env.systemUpdate`, `sqlIamTpl=datahub.sql.iam.env.systemUpdate`, and `esIamTpl=datahub.elasticsearch.iam.env.systemUpdate` so optional `datahubSystemUpdate.sql` / `sql.iam` / `elasticsearch.iam` apply **only** there; restore-indices and hourly cron keep the defaults above.

## DataHub System Cron Hourly Configuration

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>datahubSystemCronHourly.enabled</code></td>
<td>boolean</td>
<td><code>false</code></td>
<td>Enable hourly system cron job. Note: This feature is not ready yet, DO NOT enable.</td>
</tr>
<tr>
<td><code>datahubSystemCronHourly.image.repository</code></td>
<td>string</td>
<td><code>795586375822.dkr.ecr.us-west-2.amazonaws.com/datahub-upgrade</code></td>
<td>Docker image repository for hourly cron job.</td>
</tr>
<tr>
<td><code>datahubSystemCronHourly.image.tag</code></td>
<td>string</td>
<td><code></code></td>
<td>Docker image tag for hourly cron job. Defaults to global.datahub.version if not specified.</td>
</tr>
<tr>
<td><code>datahubSystemCronHourly.jvmOpts.XX</code></td>
<td>string</td>
<td><code>:+ExitOnOutOfMemoryError -XX:MaxRAMPercentage=75.0</code></td>
<td>JVM XX options for hourly cron job.</td>
</tr>
</tbody>
</table>

## Additional Configuration Options

### Host Aliases

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>hostAliases</code></td>
<td>array</td>
<td><code>[]</code></td>
<td>Custom host aliases for resolving hostnames to IP addresses.</td>
</tr>
</tbody>
</table>

### SSL Configuration for Kafka

<table>
<thead>
<tr>
<th>Configuration Path</th>
<th>Type</th>
<th>Default</th>
<th>Description</th>
</tr>
</thead>
<tbody>
<tr>
<td><code>credentialsAndCertsSecrets.name</code></td>
<td>string</td>
<td><code></code></td>
<td>Kubernetes secret name containing SSL certificates and credentials.</td>
</tr>
<tr>
<td><code>credentialsAndCertsSecrets.path</code></td>
<td>string</td>
<td><code>/mnt/datahub/certs</code></td>
<td>Path where SSL certificates are mounted in containers.</td>
</tr>
<tr>
<td><code>credentialsAndCertsSecrets.secureEnv.ssl.key.password</code></td>
<td>string</td>
<td><code></code></td>
<td>SSL key password environment variable.</td>
</tr>
<tr>
<td><code>credentialsAndCertsSecrets.secureEnv.ssl.keystore.password</code></td>
<td>string</td>
<td><code></code></td>
<td>SSL keystore password environment variable.</td>
</tr>
<tr>
<td><code>credentialsAndCertsSecrets.secureEnv.ssl.truststore.password</code></td>
<td>string</td>
<td><code></code></td>
<td>SSL truststore password environment variable.</td>
</tr>
<tr>
<td><code>springKafkaConfigurationOverrides.ssl.keystore.location</code></td>
<td>string</td>
<td><code></code></td>
<td>SSL keystore location path.</td>
</tr>
<tr>
<td><code>springKafkaConfigurationOverrides.ssl.truststore.location</code></td>
<td>string</td>
<td><code></code></td>
<td>SSL truststore location path.</td>
</tr>
<tr>
<td><code>springKafkaConfigurationOverrides.security.protocol</code></td>
<td>string</td>
<td><code></code></td>
<td>Kafka security protocol (SSL, SASL_SSL, etc.).</td>
</tr>
</tbody>
</table>
