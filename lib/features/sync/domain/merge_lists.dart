/// Combines two lists that were once both [base]: what either side added is
/// there, what either side removed is gone. New items of [local] come first.
List<T> mergeLists<T>(List<T> base, List<T> local, List<T> remote) => [
  for (final item in local)
    if (!base.contains(item) && !remote.contains(item)) item,
  for (final item in remote)
    if (!base.contains(item) || local.contains(item)) item,
];
