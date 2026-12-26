// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/properties/devenv-captionclass-property
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+

// local object: the CaptionClass properties of its own fields, pages and subscribers are what is under test.
table 91111 "REC CapOpen Line"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; HeaderId; Code[10]) { }
        field(2; LineNo; Integer) { }
        field(3; Tag; Code[10]) { }
        field(4; FDec; Decimal) { CaptionClass = 'CCL,Dec'; }
        field(5; FInt; Integer) { CaptionClass = 'CCL,Int'; }
        field(6; FBool; Boolean) { CaptionClass = 'CCL,Bool'; }
        field(7; FText; Text[30]) { CaptionClass = 'CCL,Text'; }
        field(8; FCode; Code[10]) { CaptionClass = 'CCL,Code'; }
        field(9; FDate; Date) { CaptionClass = 'CCL,Date'; }
        field(10; FEnum; Enum "REC CapOpen Kind") { CaptionClass = 'CCL,Enum'; }
        field(11; FVar; Decimal) { CaptionClass = 'CCL,Var'; }
        field(12; Expr; Text[30]) { CaptionClass = ExprCap(); }
    }
    keys { key(PK; HeaderId, LineNo) { Clustered = true; } }

    procedure ExprCap(): Text
    var
        Log: Codeunit "REC CapOpen Log";
    begin
        Log.AddRun('r(' + Tag + ')');
        exit('CCL,E' + Tag);
    end;
}
