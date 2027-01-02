# Business Use Cases — Layer 5: Analyze

**Business goal:** Discover hidden relationships and answer questions with evidence.

## Scenario: Find influential people around Organization Alpha and answer "What is known about them?"

### Graph Analytics (Neo4j GDS)

```cypher
// Example (run in Neo4j Browser or via Neo4j MCP)
CALL gds.graph.project('caseGraph', 'Person', 'RELATED_TO')
YIELD graphName;
CALL gds.pageRank.stream('caseGraph')
YIELD nodeId, score
RETURN gds.util.asNode(nodeId).name AS person, score
ORDER BY score DESC
LIMIT 10;
```

### AI / RAG (LangChain)

Use the RAG setup from Lab 3. Ask questions such as:
- "What is known about Organization Alpha?"
- "List people linked to the target with source citations."

### Correlation & Entity Resolution

Propose matches between entities from Nutch crawls and HUMINT reports. An analyst confirms before writing the relationship to Neo4j.

## Next action

Continue with [Investigate (MCP)](06-investigate-mcp.md). Technical walkthrough: [Lab 5: Intelligence and AI Analytics](../05-analyze-gds-rag.md).

## Conclusion

Analyze scenario complete. Ranked entities, grounded answers, and confirmed links are available.
