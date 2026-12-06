// Do not hide historical loads by UUID. Whether a load is still pending must
// be derived from the local invoice/submission data so the customer report
// and supplier account always use the same synchronized source.
const resolvedPendingLoadUuids = <String>{};

// The customer card must not suppress undelivered loads by person. A resolved
// load is excluded only when the actual submission data proves it resolved.
const customersWithResolvedLegacyLoads = <String>{};
