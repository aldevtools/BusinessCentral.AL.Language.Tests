// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/devenv-install-and-upgrade-codeunits
// Scope: in-scope
// Fixtures used: none
// Mechanism of the de-DE leg (CI job "BC de-DE"): a session takes its language and format region from the row of its user in the table
//   "User Personalization" (fields "Language ID" and "Locale ID") when it starts. The tier's test run starts its session after the apps
//   are published, so this install code sets both fields to 1031 on every row, and inserts a row for the publishing user when there is none.
//   AL GlobalLanguage alone does not change the format region. On CI the row alone left Format in en-US, so the job also passes the
//   bc-linux input session_locale = de-DE. Only the job "BC de-DE" publishes this app, so no other leg sees de-DE.
//   The install code writes only to User Personalization, which has DataPerCompany = false, and raises no error.
// BC versions: 27.5, 28.5, 29.0

codeunit 62900 "LT DE Install"
{
    Subtype = Install;

    trigger OnInstallAppPerDatabase()
    var
        UserPersonalization: Record "User Personalization";
    begin
        UserPersonalization.SetRange("User SID", UserSecurityId());
        if UserPersonalization.IsEmpty() then begin
            UserPersonalization.Reset();
            UserPersonalization.Init();
            UserPersonalization."User SID" := UserSecurityId();
            if UserPersonalization.Insert() then;
        end;
        UserPersonalization.Reset();
        UserPersonalization.ModifyAll("Language ID", 1031);
        UserPersonalization.ModifyAll("Locale ID", 1031);
    end;
}
