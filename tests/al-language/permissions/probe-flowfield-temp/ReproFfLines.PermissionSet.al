using Microsoft.Purchases.Document;

permissionset 99700 "REPRO FF PLREAD"
{
    Assignable = true;
    Permissions = tabledata "Purchase Line" = R;
}
