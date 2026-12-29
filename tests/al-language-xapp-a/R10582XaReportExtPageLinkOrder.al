// Cross-app fixture for al-runner issue 10582: reports that report extensions of other apps extend.
// "RXI A ..": saved from the request page (tests: tests/al-language-onprem/reports/extensions/OtherAppExtensionSaveAsXml.al).
// "RXI B1", "RXI B2": DataItemLinkReference to an ancestor. "RXI C1", "C3", "C5": two extensions of one app.
// "RXI W..": order of the extending apps when an app that does not extend the report stands between them.
// "RXI A Log": the trigger trace of the "RXI A .." extensions. A log of its own: one SingleInstance codeunit
// per test codeunit ("RXI Log" belongs to "RXI Tests").
codeunit 66815 "RXI A Log"
{
    SingleInstance = true;

    var
        Entries: Text;

    procedure Add(Entry: Text)
    begin
        Entries += Entry + ' ';
    end;

    procedure Take() Result: Text
    begin
        Result := Entries;
        Entries := '';
    end;
}

report 99173 "RXI A LoNN" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } requestpage { layout { area(Content) { field(F0; V0) { ApplicationArea = All; } } } } var V0: Integer; }
report 99174 "RXI A LoBN" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } requestpage { layout { area(Content) { field(F0; V0) { ApplicationArea = All; } } } } var V0: Integer; }
report 99175 "RXI A LoDN" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } requestpage { layout { area(Content) { field(F0; V0) { ApplicationArea = All; } } } } var V0: Integer; }
report 99176 "RXI A LoBB" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } requestpage { layout { area(Content) { field(F0; V0) { ApplicationArea = All; } } } } var V0: Integer; }
report 99177 "RXI A HiNN" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } requestpage { layout { area(Content) { field(F0; V0) { ApplicationArea = All; } } } } var V0: Integer; }
report 99178 "RXI A HiBN" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } requestpage { layout { area(Content) { field(F0; V0) { ApplicationArea = All; } } } } var V0: Integer; }
report 99179 "RXI A HiDN" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } requestpage { layout { area(Content) { field(F0; V0) { ApplicationArea = All; } } } } var V0: Integer; }
report 99180 "RXI A HiBB" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } requestpage { layout { area(Content) { field(F0; V0) { ApplicationArea = All; } } } } var V0: Integer; }
report 99181 "RXI A Ind" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } requestpage { layout { area(Content) { field(F0; V0) { ApplicationArea = All; } } } } var V0: Integer; }
report 99182 "RXI A One" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } requestpage { layout { area(Content) { field(F0; V0) { ApplicationArea = All; } } } } var V0: Integer; }
report 99183 "RXI A OneP" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } requestpage { layout { area(Content) { field(F0; V0) { ApplicationArea = All; } } } } var V0: Integer; }

report 99184 "RXI B1" { dataset { dataitem(Root; "RXI Doc") { DataItemTableView = where(HeadNo = const(0)); column(R; No) { } dataitem(Mid; "RXI Doc") { DataItemLink = HeadNo = field(No); column(M; No) { } dataitem(Par; "RXI Doc") { DataItemLink = HeadNo = field(No); column(P; No) { } dataitem(Anchor; Integer) { DataItemTableView = where(Number = const(1)); column(An; Number) { } } } } } } }
report 99185 "RXI B2" { dataset { dataitem(Root; "RXI Doc") { DataItemTableView = where(HeadNo = const(0)); column(R; No) { } dataitem(Mid; "RXI Doc") { DataItemLink = HeadNo = field(No); column(M; No) { } dataitem(Par; "RXI Doc") { DataItemLink = HeadNo = field(No); column(P; No) { } dataitem(Anchor; Integer) { DataItemTableView = where(Number = const(1)); column(An; Number) { } } } } } } }

report 99186 "RXI C1" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } } } } }
report 99187 "RXI C3" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } } } } }
report 99188 "RXI C5" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } dataitem(Line; Integer) { DataItemTableView = where(Number = const(1)); column(L; Number) { } } } } }

report 99192 "RXI W1" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 99193 "RXI W2" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 99194 "RXI W3" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 99195 "RXI W4" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 99196 "RXI W5" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 99197 "RXI W6" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 99198 "RXI W9" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
report 99199 "RXI W13" { dataset { dataitem(Head; Integer) { DataItemTableView = where(Number = const(1)); column(H; Number) { } } } }
