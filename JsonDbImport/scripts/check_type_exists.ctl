#uses "json-importer/TypeManager"

main()
{
  string typeName = "TestDP001Type";

  DebugN("Checking if type exists: " + typeName);

  bool exists = checkTypeExists(typeName);

  if (exists)
  {
    DebugN("✓ SUCCESS! Type '" + typeName + "' exists!");

    dyn_string types = dpTypes(typeName);
    DebugN("Type elements found: " + dynlen(types));

    for (int i = 1; i <= dynlen(types); i++)
    {
      DebugN("  - " + types[i]);
    }
  }
  else
  {
    DebugN("✗ FAILED! Type '" + typeName + "' does not exist!");
  }
}
