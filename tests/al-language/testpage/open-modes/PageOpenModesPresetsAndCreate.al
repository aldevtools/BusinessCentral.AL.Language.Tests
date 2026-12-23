// BC Documentation: https://learn.microsoft.com/en-us/dynamics365/business-central/dev-itpro/developer/methods-auto/page/page-editable-method
// Scope: in-scope (Cloud)
// Fixtures used: Assert
// local object: the pages under test (page type, properties, triggers and extensions are what each row measures), their
//   table and launcher pages; the tests commit.
// Probe (al-runner issues 10768, 10770, 10776): what a page shows and allows in each way of opening it.
// Axes: page variable preset (none, Editable(false), Editable(true)) x route (TestPage.Trap, PageHandler, ModalPageHandler)
//   x page type, page and extension properties, source table and view, triggers, parts and actions; call sequences on one
//   Page variable and one TestPage; OpenNew and RunPageMode = Create on restricted pages.
// Each row is one Assert: pe = TestPage.Editable, no = "No.", nameE/noteE = Editable of the Name field and of the field bound
// to a page variable, cap = Caption, rows = records in the table. Measured on BC 28.5.
// No handler name here starts with another name of the same HandlerFunctions list: with 'H_List,H_Doc,H_ListPlus' BC 28.5
// passed all three rows' Asserts, then failed the test with "The following UI handlers were not executed: lus".

table 75001 "PAG OMa Row"
{
    DataClassification = SystemMetadata;

    fields
    {
        field(1; "No."; Code[10]) { }
        field(2; Name; Text[30]) { }
    }
    keys { key(PK; "No.") { Clustered = true; } }
}
page 75000 "PAG OMa Sub"
{
    PageType = CardPart;
    SourceTable = "PAG OMa Row";
    layout { area(Content) { field(PartName; Rec.Name) { ApplicationArea = All; } } }
}
page 75001 "PAG OMa Plain"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75002 "PAG OMa ROProp"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75003 "PAG OMa EdTrue"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    Editable = true;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75004 "PAG OMa InsOff"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75008 "PAG OMa ModOff"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    ModifyAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75009 "PAG OMa DelOff"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    DeleteAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75010 "PAG OMa List"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75011 "PAG OMa Doc"
{
    PageType = Document;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75012 "PAG OMa ListPlus"
{
    PageType = ListPlus;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75013 "PAG OMa Wksh"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75014 "PAG OMa Dlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75015 "PAG OMa Nav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75016 "PAG OMa NoSrc"
{
    PageType = Card;
    ApplicationArea = All;


    layout { area(Content) { group(General) { field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75017 "PAG OMa Temp"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    SourceTableTemporary = true;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];
    trigger OnOpenPage() begin Rec."No." := 'T1'; Rec.Insert(); end;
}
page 75018 "PAG OMa View"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    SourceTableView = order(descending);
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75019 "PAG OMa InitOff"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];
    trigger OnInit() begin CurrPage.Editable(false); end;
}
page 75020 "PAG OMa InitOn"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];
    trigger OnInit() begin CurrPage.Editable(true); end;
}
page 75021 "PAG OMa OpenOn"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];
    trigger OnOpenPage() begin CurrPage.Editable(true); end;
}
page 75022 "PAG OMa OpenOff"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];
    trigger OnOpenPage() begin CurrPage.Editable(false); end;
}
page 75023 "PAG OMa AgrOn"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];
    trigger OnAfterGetRecord() begin CurrPage.Editable(true); end;
}
page 75024 "PAG OMa FldRO"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All; Editable = false; }
field(NoteF; Note) { ApplicationArea = All; Editable = false; } }  } }

    var
        Note: Text[30];

}
page 75026 "PAG OMa FldEd"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All; Editable = true; }
field(NoteF; Note) { ApplicationArea = All; Editable = true; } }  } }

    var
        Note: Text[30];

}
page 75027 "PAG OMa Part"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } } part(P; "PAG OMa Sub") { ApplicationArea = All; } } }

    var
        Note: Text[30];

}
page 75028 "PAG OMa Act"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }
    actions { area(Processing) { action(Go) { ApplicationArea = All; } } }
    var
        Note: Text[30];

}
page 75029 "PAG OMa ExtPart"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75030 "PAG OMa ExtAct"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75031 "PAG OMa ExtRO"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
pageextension 75000 "PAG OMa Ext Part" extends "PAG OMa ExtPart"
{
    layout { addlast(Content) { part(XP; "PAG OMa Sub") { ApplicationArea = All; } } }
}
pageextension 75001 "PAG OMa Ext Act" extends "PAG OMa ExtAct"
{
    actions { addlast(Processing) { action(XGo) { ApplicationArea = All; } } }
}
pageextension 75002 "PAG OMa Ext RO" extends "PAG OMa ExtRO"
{
    Editable = false;
}
page 75032 "PAG OMa ONInsModCard"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false; ModifyAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75033 "PAG OMa ONInsModList"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false; ModifyAllowed = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75035 "PAG OMa ONInsPart"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } } part(P; "PAG OMa Sub") { ApplicationArea = All; } } }

    var
        Note: Text[30];

}
page 75036 "PAG OMa ONModPart"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    ModifyAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } } part(P; "PAG OMa Sub") { ApplicationArea = All; } } }

    var
        Note: Text[30];

}
page 75037 "PAG OMa ONRoPart"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } } part(P; "PAG OMa Sub") { ApplicationArea = All; } } }

    var
        Note: Text[30];

}
page 75039 "PAG OMa ONRoPlus"
{
    PageType = ListPlus;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    Editable = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75041 "PAG OMa ONInsPlus"
{
    PageType = ListPlus;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75042 "PAG OMa ONModPlus"
{
    PageType = ListPlus;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    ModifyAllowed = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75043 "PAG OMa ONRoDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75046 "PAG OMa ONInsDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75049 "PAG OMa ONModDlg"
{
    PageType = StandardDialog;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    ModifyAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75050 "PAG OMa ONRoNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75051 "PAG OMa ONInsNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75055 "PAG OMa ONModNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    ModifyAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75056 "PAG OMa CrPlain"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75057 "PAG OMa CrCaption"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false; Caption = 'Given';
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75058 "PAG OMa CrDataFields"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false; DataCaptionFields = Name;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75059 "PAG OMa CrDataExpr"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false; DataCaptionExpression = Rec.Name;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75060 "PAG OMa CrRunView"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75062 "PAG OMa CrWhere"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false; SourceTableView = where(Name = const('Second'));
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75063 "PAG OMa CrPart"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } } part(P; "PAG OMa Sub") { ApplicationArea = All; } } }

    var
        Note: Text[30];

}
page 75064 "PAG OMa CrAct"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }
    actions { area(Processing) { action(Go) { ApplicationArea = All; } } }
    var
        Note: Text[30];

}
page 75065 "PAG OMa CrDelayed"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false; DelayedInsert = true;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75066 "PAG OMa CrNav"
{
    PageType = NavigatePage;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75067 "PAG OMa CrSetsCaption"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];
    trigger OnOpenPage() begin CurrPage.Caption := 'Set'; end;
}
page 75068 "PAG OMa CrSetsEditable"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];
    trigger OnOpenPage() begin CurrPage.Editable(false); end;
}
page 75070 "PAG OMa Launch"
{
    PageType = Card;
    ApplicationArea = All;
    actions { area(Processing) { action(ACrPlain) { ApplicationArea = All; RunObject = page "PAG OMa CrPlain"; RunPageMode = Create;  }
action(ACrCaption) { ApplicationArea = All; RunObject = page "PAG OMa CrCaption"; RunPageMode = Create;  }
action(ACrDataFields) { ApplicationArea = All; RunObject = page "PAG OMa CrDataFields"; RunPageMode = Create;  }
action(ACrDataExpr) { ApplicationArea = All; RunObject = page "PAG OMa CrDataExpr"; RunPageMode = Create;  }
action(ACrRunView) { ApplicationArea = All; RunObject = page "PAG OMa CrRunView"; RunPageMode = Create; RunPageView = order(descending); }
action(ACrWhere) { ApplicationArea = All; RunObject = page "PAG OMa CrWhere"; RunPageMode = Create;  }
action(ACrPart) { ApplicationArea = All; RunObject = page "PAG OMa CrPart"; RunPageMode = Create;  }
action(ACrAct) { ApplicationArea = All; RunObject = page "PAG OMa CrAct"; RunPageMode = Create;  }
action(ACrDelayed) { ApplicationArea = All; RunObject = page "PAG OMa CrDelayed"; RunPageMode = Create;  }
action(ACrNav) { ApplicationArea = All; RunObject = page "PAG OMa CrNav"; RunPageMode = Create;  }
action(ACrSetsCaption) { ApplicationArea = All; RunObject = page "PAG OMa CrSetsCaption"; RunPageMode = Create;  }
action(ACrSetsEditable) { ApplicationArea = All; RunObject = page "PAG OMa CrSetsEditable"; RunPageMode = Create;  } } }
}
page 75071 "PAG OMa XTCard"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    Editable = true;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
pageextension 75003 "PAG OMa XTCard E" extends "PAG OMa XTCard"
{
    Editable = false;
}
page 75073 "PAG OMa XTList"
{
    PageType = List;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    Editable = true;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
pageextension 75004 "PAG OMa XTList E" extends "PAG OMa XTList"
{
    Editable = false;
}
page 75074 "PAG OMa XTWksh"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    Editable = true;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
pageextension 75005 "PAG OMa XTWksh E" extends "PAG OMa XTWksh"
{
    Editable = false;
}
page 75075 "PAG OMa XFCard"
{
    PageType = Card;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    Editable = false;
    layout { area(Content) { group(General) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
pageextension 75006 "PAG OMa XFCard E" extends "PAG OMa XFCard"
{
    Editable = true;
}
page 75076 "PAG OMa WsIns"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";
    InsertAllowed = false;
    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75077 "PAG OMa WsPlain"
{
    PageType = Worksheet;
    ApplicationArea = All;
    SourceTable = "PAG OMa Row";

    layout { area(Content) { repeater(Rows) { field("No."; Rec."No.") { ApplicationArea = All; }
field(NameF; Rec.Name) { ApplicationArea = All;  }
field(NoteF; Note) { ApplicationArea = All;  } }  } }

    var
        Note: Text[30];

}
page 75078 "PAG OMa Launch2"
{
    PageType = Card;
    ApplicationArea = All;
    actions { area(Processing) { action(AWsIns) { ApplicationArea = All; RunObject = page "PAG OMa WsIns"; RunPageMode = Create; }
action(AWsPlain) { ApplicationArea = All; RunObject = page "PAG OMa WsPlain"; RunPageMode = Create; } } }
}
codeunit 75000 "PAG OMa PresetsAndCreate"
{
    Subtype = Test;
    TestPermissions = Disabled;

    var
        Assert: Codeunit Assert;

        Saw: Text;

    [Test]
    [HandlerFunctions('H_Plain,H_ROProp,H_EdTrue,H_InsOff,H_ModOff,H_DelOff,H_ExtRO')]
    procedure Editable_PresetOnPageVariable_ByRoute_Card_PageAndExtensionProperties()
    begin
        Row_Pre_Plain_None_Trap();
        Row_Pre_Plain_None_Handler();
        Row_Pre_Plain_F_Trap();
        Row_Pre_Plain_F_Handler();
        Row_Pre_Plain_T_Trap();
        Row_Pre_Plain_T_Handler();
        Row_Pre_ROProp_None_Trap();
        Row_Pre_ROProp_None_Handler();
        Row_Pre_ROProp_F_Trap();
        Row_Pre_ROProp_F_Handler();
        Row_Pre_ROProp_T_Trap();
        Row_Pre_ROProp_T_Handler();
        Row_Pre_EdTrue_None_Trap();
        Row_Pre_EdTrue_None_Handler();
        Row_Pre_EdTrue_F_Trap();
        Row_Pre_EdTrue_F_Handler();
        Row_Pre_EdTrue_T_Trap();
        Row_Pre_EdTrue_T_Handler();
        Row_Pre_InsOff_None_Trap();
        Row_Pre_InsOff_None_Handler();
        Row_Pre_InsOff_F_Trap();
        Row_Pre_InsOff_F_Handler();
        Row_Pre_InsOff_T_Trap();
        Row_Pre_InsOff_T_Handler();
        Row_Pre_ModOff_None_Trap();
        Row_Pre_ModOff_None_Handler();
        Row_Pre_ModOff_F_Trap();
        Row_Pre_ModOff_F_Handler();
        Row_Pre_ModOff_T_Trap();
        Row_Pre_ModOff_T_Handler();
        Row_Pre_DelOff_None_Trap();
        Row_Pre_DelOff_None_Handler();
        Row_Pre_DelOff_F_Trap();
        Row_Pre_DelOff_F_Handler();
        Row_Pre_DelOff_T_Trap();
        Row_Pre_DelOff_T_Handler();
        Row_Pre_ExtRO_None_Trap();
        Row_Pre_ExtRO_None_Handler();
        Row_Pre_ExtRO_F_Trap();
        Row_Pre_ExtRO_F_Handler();
        Row_Pre_ExtRO_T_Trap();
        Row_Pre_ExtRO_T_Handler();
    end;

    [Test]
    [HandlerFunctions('H_List,H_Doc,H_PlusList')]
    procedure Editable_PresetOnPageVariable_ByRoute_ListDocumentAndListPlus()
    begin
        Row_Pre_List_None_Trap();
        Row_Pre_List_None_Handler();
        Row_Pre_List_F_Trap();
        Row_Pre_List_F_Handler();
        Row_Pre_List_T_Trap();
        Row_Pre_List_T_Handler();
        Row_Pre_Doc_None_Trap();
        Row_Pre_Doc_None_Handler();
        Row_Pre_Doc_F_Trap();
        Row_Pre_Doc_F_Handler();
        Row_Pre_Doc_T_Trap();
        Row_Pre_Doc_T_Handler();
        Row_Pre_ListPlus_None_Trap();
        Row_Pre_ListPlus_None_Handler();
        Row_Pre_ListPlus_F_Trap();
        Row_Pre_ListPlus_F_Handler();
        Row_Pre_ListPlus_T_Trap();
        Row_Pre_ListPlus_T_Handler();
    end;

    [Test]
    [HandlerFunctions('H_Wksh,HM_Dlg,HM_Nav')]
    procedure Editable_PresetOnPageVariable_ByRoute_WorksheetDialogAndNavigatePage()
    begin
        Row_Pre_Wksh_None_Trap();
        Row_Pre_Wksh_None_Handler();
        Row_Pre_Wksh_F_Trap();
        Row_Pre_Wksh_F_Handler();
        Row_Pre_Wksh_T_Trap();
        Row_Pre_Wksh_T_Handler();
        Row_Pre_Dlg_None_Modal();
        Row_Pre_Dlg_F_Modal();
        Row_Pre_Dlg_T_Modal();
        Row_Pre_Nav_None_Modal();
        Row_Pre_Nav_F_Modal();
        Row_Pre_Nav_T_Modal();
    end;

    [Test]
    [HandlerFunctions('H_NoSrc,H_Temp,H_View')]
    procedure Editable_PresetOnPageVariable_ByRoute_SourceTableAndView()
    begin
        Row_Pre_NoSrc_None_Trap();
        Row_Pre_NoSrc_None_Handler();
        Row_Pre_NoSrc_F_Trap();
        Row_Pre_NoSrc_F_Handler();
        Row_Pre_NoSrc_T_Trap();
        Row_Pre_NoSrc_T_Handler();
        Row_Pre_Temp_None_Trap();
        Row_Pre_Temp_None_Handler();
        Row_Pre_Temp_F_Trap();
        Row_Pre_Temp_F_Handler();
        Row_Pre_Temp_T_Trap();
        Row_Pre_Temp_T_Handler();
        Row_Pre_View_None_Trap();
        Row_Pre_View_None_Handler();
        Row_Pre_View_F_Trap();
        Row_Pre_View_F_Handler();
        Row_Pre_View_T_Trap();
        Row_Pre_View_T_Handler();
    end;

    [Test]
    [HandlerFunctions('H_InitOff,H_InitOn,H_OpenOn,H_OpenOff,H_AgrOn')]
    procedure Editable_PresetOnPageVariable_AgainstCurrPageEditableInTriggers()
    begin
        Row_Pre_InitOff_None_Trap();
        Row_Pre_InitOff_None_Handler();
        Row_Pre_InitOff_F_Trap();
        Row_Pre_InitOff_F_Handler();
        Row_Pre_InitOff_T_Trap();
        Row_Pre_InitOff_T_Handler();
        Row_Pre_InitOn_None_Trap();
        Row_Pre_InitOn_None_Handler();
        Row_Pre_InitOn_F_Trap();
        Row_Pre_InitOn_F_Handler();
        Row_Pre_InitOn_T_Trap();
        Row_Pre_InitOn_T_Handler();
        Row_Pre_OpenOn_None_Trap();
        Row_Pre_OpenOn_None_Handler();
        Row_Pre_OpenOn_F_Trap();
        Row_Pre_OpenOn_F_Handler();
        Row_Pre_OpenOn_T_Trap();
        Row_Pre_OpenOn_T_Handler();
        Row_Pre_OpenOff_None_Trap();
        Row_Pre_OpenOff_None_Handler();
        Row_Pre_OpenOff_F_Trap();
        Row_Pre_OpenOff_F_Handler();
        Row_Pre_OpenOff_T_Trap();
        Row_Pre_OpenOff_T_Handler();
        Row_Pre_AgrOn_None_Trap();
        Row_Pre_AgrOn_None_Handler();
        Row_Pre_AgrOn_F_Trap();
        Row_Pre_AgrOn_F_Handler();
        Row_Pre_AgrOn_T_Trap();
        Row_Pre_AgrOn_T_Handler();
    end;

    [Test]
    [HandlerFunctions('H_FldRO,H_FldEd,H_Part,H_Act,H_ExtPart,H_ExtAct')]
    procedure Editable_PresetOnPageVariable_ControlPartActionAndExtension()
    begin
        Row_Pre_FldRO_None_Trap();
        Row_Pre_FldRO_None_Handler();
        Row_Pre_FldRO_F_Trap();
        Row_Pre_FldRO_F_Handler();
        Row_Pre_FldRO_T_Trap();
        Row_Pre_FldRO_T_Handler();
        Row_Pre_FldEd_None_Trap();
        Row_Pre_FldEd_None_Handler();
        Row_Pre_FldEd_F_Trap();
        Row_Pre_FldEd_F_Handler();
        Row_Pre_FldEd_T_Trap();
        Row_Pre_FldEd_T_Handler();
        Row_Pre_Part_None_Trap();
        Row_Pre_Part_None_Handler();
        Row_Pre_Part_F_Trap();
        Row_Pre_Part_F_Handler();
        Row_Pre_Part_T_Trap();
        Row_Pre_Part_T_Handler();
        Row_Pre_Act_None_Trap();
        Row_Pre_Act_None_Handler();
        Row_Pre_Act_F_Trap();
        Row_Pre_Act_F_Handler();
        Row_Pre_Act_T_Trap();
        Row_Pre_Act_T_Handler();
        Row_Pre_ExtPart_None_Trap();
        Row_Pre_ExtPart_None_Handler();
        Row_Pre_ExtPart_F_Trap();
        Row_Pre_ExtPart_F_Handler();
        Row_Pre_ExtPart_T_Trap();
        Row_Pre_ExtPart_T_Handler();
        Row_Pre_ExtAct_None_Trap();
        Row_Pre_ExtAct_None_Handler();
        Row_Pre_ExtAct_F_Trap();
        Row_Pre_ExtAct_F_Handler();
        Row_Pre_ExtAct_T_Trap();
        Row_Pre_ExtAct_T_Handler();
    end;

    [Test]
    [HandlerFunctions('H_Plain')]
    procedure Editable_PresetOnPageVariable_LastsOneRunOfTheVariable()
    begin
        Row_Seq_SecondRunClosed();
        Row_Seq_SecondRunOpen();
        Row_Seq_SecondRunHandler();
        Row_Seq_TrapThenHandler();
        Row_Seq_HandlerThenTrap();
        Row_Seq_FalseThenTrue();
        Row_Seq_BetweenRunsTrue();
        Row_Seq_ClearThenRun();
        Row_Seq_VarReads();
    end;

    [Test]
    procedure Editable_PresetOnPageVariable_AfterReuseOfTheTestPage()
    begin
        Row_Seq_ReuseOpenEdit();
        Row_Seq_ReuseOpenView();
        Row_Seq_ReuseOpenNew();
        Row_Seq_ReuseOtherVar();
        Row_Seq_ReuseStatic();
    end;

    [Test]
    procedure OpenNew_OnRestrictedPage_ResultByPropertyAndPageType()
    begin
        Row_New_ONInsModCard();
        Row_New_ONInsModList();
        Row_New_ONInsPart();
        Row_New_ONModPart();
        Row_New_ONRoPart();
        Row_New_ONRoPlus();
        Row_New_ONModPlus();
        Row_New_ONRoDlg();
        Row_New_ONInsDlg();
        Row_New_ONModDlg();
        Row_New_ONRoNav();
        Row_New_ONInsNav();
        Row_New_ONModNav();
    end;

    [Test]
    [HandlerFunctions('HC_CrNav')]
    procedure RunPageModeCreate_InsertDenied_CaptionAndEditableByPageShape()
    begin
        Row_Cr_CrCaption();
        Row_Cr_CrDataFields();
        Row_Cr_CrDataExpr();
        Row_Cr_CrRunView();
        Row_Cr_CrWhere();
        Row_Cr_CrPart();
        Row_Cr_CrAct();
        Row_Cr_CrDelayed();
        Row_Cr_CrNav();
        Row_Cr_CrSetsCaption();
        Row_Cr_CrSetsEditable();
    end;

    [Test]
    [HandlerFunctions('H_XTCard,H_XTList,H_XTWksh,H_XFCard')]
    procedure Editable_PageAndPageExtensionDisagree_ByRoute()
    begin
        Row_Xt_XTCard_None_Trap();
        Row_Xt_XTCard_T_Trap();
        Row_Xt_XTCard_OpenEdit();
        Row_Xt_XTCard_OpenView();
        Row_Xt_XTCard_OpenNew();
        Row_Xt_XTCard_Handler();
        Row_Xt_XTList_None_Trap();
        Row_Xt_XTList_T_Trap();
        Row_Xt_XTList_OpenEdit();
        Row_Xt_XTList_OpenView();
        Row_Xt_XTList_OpenNew();
        Row_Xt_XTList_Handler();
        Row_Xt_XTWksh_None_Trap();
        Row_Xt_XTWksh_T_Trap();
        Row_Xt_XTWksh_OpenEdit();
        Row_Xt_XTWksh_OpenView();
        Row_Xt_XTWksh_Handler();
        Row_Xt_XFCard_None_Trap();
        Row_Xt_XFCard_T_Trap();
        Row_Xt_XFCard_OpenEdit();
        Row_Xt_XFCard_OpenView();
        Row_Xt_XFCard_OpenNew();
        Row_Xt_XFCard_Handler();
    end;

    local procedure Row_Pre_Plain_None_Trap()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Plain_None_Trap');
    end;

    local procedure Row_Pre_Plain_None_Handler()
    var
        Pg: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Plain_None_Handler');
    end;

    local procedure Row_Pre_Plain_F_Trap()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_Plain_F_Trap');
    end;

    local procedure Row_Pre_Plain_F_Handler()
    var
        Pg: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_Plain_F_Handler');
    end;

    local procedure Row_Pre_Plain_T_Trap()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Plain_T_Trap');
    end;

    local procedure Row_Pre_Plain_T_Handler()
    var
        Pg: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Plain_T_Handler');
    end;

    local procedure Row_Pre_ROProp_None_Trap()
    var
        Pg: Page "PAG OMa ROProp";
        P: TestPage "PAG OMa ROProp";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ROProp_None_Trap');
    end;

    local procedure Row_Pre_ROProp_None_Handler()
    var
        Pg: Page "PAG OMa ROProp";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ROProp_None_Handler');
    end;

    local procedure Row_Pre_ROProp_F_Trap()
    var
        Pg: Page "PAG OMa ROProp";
        P: TestPage "PAG OMa ROProp";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ROProp_F_Trap');
    end;

    local procedure Row_Pre_ROProp_F_Handler()
    var
        Pg: Page "PAG OMa ROProp";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ROProp_F_Handler');
    end;

    local procedure Row_Pre_ROProp_T_Trap()
    var
        Pg: Page "PAG OMa ROProp";
        P: TestPage "PAG OMa ROProp";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ROProp_T_Trap');
    end;

    local procedure Row_Pre_ROProp_T_Handler()
    var
        Pg: Page "PAG OMa ROProp";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ROProp_T_Handler');
    end;

    local procedure Row_Pre_EdTrue_None_Trap()
    var
        Pg: Page "PAG OMa EdTrue";
        P: TestPage "PAG OMa EdTrue";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_EdTrue_None_Trap');
    end;

    local procedure Row_Pre_EdTrue_None_Handler()
    var
        Pg: Page "PAG OMa EdTrue";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_EdTrue_None_Handler');
    end;

    local procedure Row_Pre_EdTrue_F_Trap()
    var
        Pg: Page "PAG OMa EdTrue";
        P: TestPage "PAG OMa EdTrue";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_EdTrue_F_Trap');
    end;

    local procedure Row_Pre_EdTrue_F_Handler()
    var
        Pg: Page "PAG OMa EdTrue";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_EdTrue_F_Handler');
    end;

    local procedure Row_Pre_EdTrue_T_Trap()
    var
        Pg: Page "PAG OMa EdTrue";
        P: TestPage "PAG OMa EdTrue";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_EdTrue_T_Trap');
    end;

    local procedure Row_Pre_EdTrue_T_Handler()
    var
        Pg: Page "PAG OMa EdTrue";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_EdTrue_T_Handler');
    end;

    local procedure Row_Pre_InsOff_None_Trap()
    var
        Pg: Page "PAG OMa InsOff";
        P: TestPage "PAG OMa InsOff";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_InsOff_None_Trap');
    end;

    local procedure Row_Pre_InsOff_None_Handler()
    var
        Pg: Page "PAG OMa InsOff";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_InsOff_None_Handler');
    end;

    local procedure Row_Pre_InsOff_F_Trap()
    var
        Pg: Page "PAG OMa InsOff";
        P: TestPage "PAG OMa InsOff";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_InsOff_F_Trap');
    end;

    local procedure Row_Pre_InsOff_F_Handler()
    var
        Pg: Page "PAG OMa InsOff";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_InsOff_F_Handler');
    end;

    local procedure Row_Pre_InsOff_T_Trap()
    var
        Pg: Page "PAG OMa InsOff";
        P: TestPage "PAG OMa InsOff";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_InsOff_T_Trap');
    end;

    local procedure Row_Pre_InsOff_T_Handler()
    var
        Pg: Page "PAG OMa InsOff";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_InsOff_T_Handler');
    end;

    local procedure Row_Pre_ModOff_None_Trap()
    var
        Pg: Page "PAG OMa ModOff";
        P: TestPage "PAG OMa ModOff";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;noteE=Yes;', Saw, 'Pre_ModOff_None_Trap');
    end;

    local procedure Row_Pre_ModOff_None_Handler()
    var
        Pg: Page "PAG OMa ModOff";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;noteE=Yes;', Saw, 'Pre_ModOff_None_Handler');
    end;

    local procedure Row_Pre_ModOff_F_Trap()
    var
        Pg: Page "PAG OMa ModOff";
        P: TestPage "PAG OMa ModOff";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ModOff_F_Trap');
    end;

    local procedure Row_Pre_ModOff_F_Handler()
    var
        Pg: Page "PAG OMa ModOff";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ModOff_F_Handler');
    end;

    local procedure Row_Pre_ModOff_T_Trap()
    var
        Pg: Page "PAG OMa ModOff";
        P: TestPage "PAG OMa ModOff";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;noteE=Yes;', Saw, 'Pre_ModOff_T_Trap');
    end;

    local procedure Row_Pre_ModOff_T_Handler()
    var
        Pg: Page "PAG OMa ModOff";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;noteE=Yes;', Saw, 'Pre_ModOff_T_Handler');
    end;

    local procedure Row_Pre_DelOff_None_Trap()
    var
        Pg: Page "PAG OMa DelOff";
        P: TestPage "PAG OMa DelOff";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_DelOff_None_Trap');
    end;

    local procedure Row_Pre_DelOff_None_Handler()
    var
        Pg: Page "PAG OMa DelOff";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_DelOff_None_Handler');
    end;

    local procedure Row_Pre_DelOff_F_Trap()
    var
        Pg: Page "PAG OMa DelOff";
        P: TestPage "PAG OMa DelOff";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_DelOff_F_Trap');
    end;

    local procedure Row_Pre_DelOff_F_Handler()
    var
        Pg: Page "PAG OMa DelOff";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_DelOff_F_Handler');
    end;

    local procedure Row_Pre_DelOff_T_Trap()
    var
        Pg: Page "PAG OMa DelOff";
        P: TestPage "PAG OMa DelOff";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_DelOff_T_Trap');
    end;

    local procedure Row_Pre_DelOff_T_Handler()
    var
        Pg: Page "PAG OMa DelOff";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_DelOff_T_Handler');
    end;

    local procedure Row_Pre_ExtRO_None_Trap()
    var
        Pg: Page "PAG OMa ExtRO";
        P: TestPage "PAG OMa ExtRO";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ExtRO_None_Trap');
    end;

    local procedure Row_Pre_ExtRO_None_Handler()
    var
        Pg: Page "PAG OMa ExtRO";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ExtRO_None_Handler');
    end;

    local procedure Row_Pre_ExtRO_F_Trap()
    var
        Pg: Page "PAG OMa ExtRO";
        P: TestPage "PAG OMa ExtRO";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ExtRO_F_Trap');
    end;

    local procedure Row_Pre_ExtRO_F_Handler()
    var
        Pg: Page "PAG OMa ExtRO";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ExtRO_F_Handler');
    end;

    local procedure Row_Pre_ExtRO_T_Trap()
    var
        Pg: Page "PAG OMa ExtRO";
        P: TestPage "PAG OMa ExtRO";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ExtRO_T_Trap');
    end;

    local procedure Row_Pre_ExtRO_T_Handler()
    var
        Pg: Page "PAG OMa ExtRO";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ExtRO_T_Handler');
    end;

    local procedure Row_Pre_List_None_Trap()
    var
        Pg: Page "PAG OMa List";
        P: TestPage "PAG OMa List";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_List_None_Trap');
    end;

    local procedure Row_Pre_List_None_Handler()
    var
        Pg: Page "PAG OMa List";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_List_None_Handler');
    end;

    local procedure Row_Pre_List_F_Trap()
    var
        Pg: Page "PAG OMa List";
        P: TestPage "PAG OMa List";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_List_F_Trap');
    end;

    local procedure Row_Pre_List_F_Handler()
    var
        Pg: Page "PAG OMa List";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_List_F_Handler');
    end;

    local procedure Row_Pre_List_T_Trap()
    var
        Pg: Page "PAG OMa List";
        P: TestPage "PAG OMa List";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_List_T_Trap');
    end;

    local procedure Row_Pre_List_T_Handler()
    var
        Pg: Page "PAG OMa List";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_List_T_Handler');
    end;

    local procedure Row_Pre_Doc_None_Trap()
    var
        Pg: Page "PAG OMa Doc";
        P: TestPage "PAG OMa Doc";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Doc_None_Trap');
    end;

    local procedure Row_Pre_Doc_None_Handler()
    var
        Pg: Page "PAG OMa Doc";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Doc_None_Handler');
    end;

    local procedure Row_Pre_Doc_F_Trap()
    var
        Pg: Page "PAG OMa Doc";
        P: TestPage "PAG OMa Doc";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_Doc_F_Trap');
    end;

    local procedure Row_Pre_Doc_F_Handler()
    var
        Pg: Page "PAG OMa Doc";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_Doc_F_Handler');
    end;

    local procedure Row_Pre_Doc_T_Trap()
    var
        Pg: Page "PAG OMa Doc";
        P: TestPage "PAG OMa Doc";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Doc_T_Trap');
    end;

    local procedure Row_Pre_Doc_T_Handler()
    var
        Pg: Page "PAG OMa Doc";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Doc_T_Handler');
    end;

    local procedure Row_Pre_ListPlus_None_Trap()
    var
        Pg: Page "PAG OMa ListPlus";
        P: TestPage "PAG OMa ListPlus";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_ListPlus_None_Trap');
    end;

    local procedure Row_Pre_ListPlus_None_Handler()
    var
        Pg: Page "PAG OMa ListPlus";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_ListPlus_None_Handler');
    end;

    local procedure Row_Pre_ListPlus_F_Trap()
    var
        Pg: Page "PAG OMa ListPlus";
        P: TestPage "PAG OMa ListPlus";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ListPlus_F_Trap');
    end;

    local procedure Row_Pre_ListPlus_F_Handler()
    var
        Pg: Page "PAG OMa ListPlus";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ListPlus_F_Handler');
    end;

    local procedure Row_Pre_ListPlus_T_Trap()
    var
        Pg: Page "PAG OMa ListPlus";
        P: TestPage "PAG OMa ListPlus";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_ListPlus_T_Trap');
    end;

    local procedure Row_Pre_ListPlus_T_Handler()
    var
        Pg: Page "PAG OMa ListPlus";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_ListPlus_T_Handler');
    end;

    local procedure Row_Pre_Wksh_None_Trap()
    var
        Pg: Page "PAG OMa Wksh";
        P: TestPage "PAG OMa Wksh";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Wksh_None_Trap');
    end;

    local procedure Row_Pre_Wksh_None_Handler()
    var
        Pg: Page "PAG OMa Wksh";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Wksh_None_Handler');
    end;

    local procedure Row_Pre_Wksh_F_Trap()
    var
        Pg: Page "PAG OMa Wksh";
        P: TestPage "PAG OMa Wksh";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;noteE=No;', Saw, 'Pre_Wksh_F_Trap');
    end;

    local procedure Row_Pre_Wksh_F_Handler()
    var
        Pg: Page "PAG OMa Wksh";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;noteE=No;', Saw, 'Pre_Wksh_F_Handler');
    end;

    local procedure Row_Pre_Wksh_T_Trap()
    var
        Pg: Page "PAG OMa Wksh";
        P: TestPage "PAG OMa Wksh";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Wksh_T_Trap');
    end;

    local procedure Row_Pre_Wksh_T_Handler()
    var
        Pg: Page "PAG OMa Wksh";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Wksh_T_Handler');
    end;

    local procedure Row_Pre_Dlg_None_Modal()
    var
        Pg: Page "PAG OMa Dlg";
    begin
        Init();
        Pg.RunModal();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Dlg_None_Modal');
    end;

    local procedure Row_Pre_Dlg_F_Modal()
    var
        Pg: Page "PAG OMa Dlg";
    begin
        Init();
        Pg.Editable(false); Pg.RunModal();
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;noteE=No;', Saw, 'Pre_Dlg_F_Modal');
    end;

    local procedure Row_Pre_Dlg_T_Modal()
    var
        Pg: Page "PAG OMa Dlg";
    begin
        Init();
        Pg.Editable(true); Pg.RunModal();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Dlg_T_Modal');
    end;

    local procedure Row_Pre_Nav_None_Modal()
    var
        Pg: Page "PAG OMa Nav";
    begin
        Init();
        Pg.RunModal();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Nav_None_Modal');
    end;

    local procedure Row_Pre_Nav_F_Modal()
    var
        Pg: Page "PAG OMa Nav";
    begin
        Init();
        Pg.Editable(false); Pg.RunModal();
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;noteE=No;', Saw, 'Pre_Nav_F_Modal');
    end;

    local procedure Row_Pre_Nav_T_Modal()
    var
        Pg: Page "PAG OMa Nav";
    begin
        Init();
        Pg.Editable(true); Pg.RunModal();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Nav_T_Modal');
    end;

    local procedure Row_Pre_NoSrc_None_Trap()
    var
        Pg: Page "PAG OMa NoSrc";
        P: TestPage "PAG OMa NoSrc";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;noteE=Yes;', Saw, 'Pre_NoSrc_None_Trap');
    end;

    local procedure Row_Pre_NoSrc_None_Handler()
    var
        Pg: Page "PAG OMa NoSrc";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;noteE=Yes;', Saw, 'Pre_NoSrc_None_Handler');
    end;

    local procedure Row_Pre_NoSrc_F_Trap()
    var
        Pg: Page "PAG OMa NoSrc";
        P: TestPage "PAG OMa NoSrc";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;noteE=No;', Saw, 'Pre_NoSrc_F_Trap');
    end;

    local procedure Row_Pre_NoSrc_F_Handler()
    var
        Pg: Page "PAG OMa NoSrc";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;noteE=No;', Saw, 'Pre_NoSrc_F_Handler');
    end;

    local procedure Row_Pre_NoSrc_T_Trap()
    var
        Pg: Page "PAG OMa NoSrc";
        P: TestPage "PAG OMa NoSrc";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;noteE=Yes;', Saw, 'Pre_NoSrc_T_Trap');
    end;

    local procedure Row_Pre_NoSrc_T_Handler()
    var
        Pg: Page "PAG OMa NoSrc";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;noteE=Yes;', Saw, 'Pre_NoSrc_T_Handler');
    end;

    local procedure Row_Pre_Temp_None_Trap()
    var
        Pg: Page "PAG OMa Temp";
        P: TestPage "PAG OMa Temp";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=T1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Temp_None_Trap');
    end;

    local procedure Row_Pre_Temp_None_Handler()
    var
        Pg: Page "PAG OMa Temp";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=T1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Temp_None_Handler');
    end;

    local procedure Row_Pre_Temp_F_Trap()
    var
        Pg: Page "PAG OMa Temp";
        P: TestPage "PAG OMa Temp";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=T1;nameE=No;noteE=No;', Saw, 'Pre_Temp_F_Trap');
    end;

    local procedure Row_Pre_Temp_F_Handler()
    var
        Pg: Page "PAG OMa Temp";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=T1;nameE=No;noteE=No;', Saw, 'Pre_Temp_F_Handler');
    end;

    local procedure Row_Pre_Temp_T_Trap()
    var
        Pg: Page "PAG OMa Temp";
        P: TestPage "PAG OMa Temp";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=T1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Temp_T_Trap');
    end;

    local procedure Row_Pre_Temp_T_Handler()
    var
        Pg: Page "PAG OMa Temp";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=T1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Temp_T_Handler');
    end;

    local procedure Row_Pre_View_None_Trap()
    var
        Pg: Page "PAG OMa View";
        P: TestPage "PAG OMa View";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R2;nameE=Yes;noteE=Yes;', Saw, 'Pre_View_None_Trap');
    end;

    local procedure Row_Pre_View_None_Handler()
    var
        Pg: Page "PAG OMa View";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R2;nameE=Yes;noteE=Yes;', Saw, 'Pre_View_None_Handler');
    end;

    local procedure Row_Pre_View_F_Trap()
    var
        Pg: Page "PAG OMa View";
        P: TestPage "PAG OMa View";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R2;nameE=No;noteE=No;', Saw, 'Pre_View_F_Trap');
    end;

    local procedure Row_Pre_View_F_Handler()
    var
        Pg: Page "PAG OMa View";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R2;nameE=No;noteE=No;', Saw, 'Pre_View_F_Handler');
    end;

    local procedure Row_Pre_View_T_Trap()
    var
        Pg: Page "PAG OMa View";
        P: TestPage "PAG OMa View";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R2;nameE=Yes;noteE=Yes;', Saw, 'Pre_View_T_Trap');
    end;

    local procedure Row_Pre_View_T_Handler()
    var
        Pg: Page "PAG OMa View";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R2;nameE=Yes;noteE=Yes;', Saw, 'Pre_View_T_Handler');
    end;

    local procedure Row_Pre_InitOff_None_Trap()
    var
        Pg: Page "PAG OMa InitOff";
        P: TestPage "PAG OMa InitOff";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_InitOff_None_Trap');
    end;

    local procedure Row_Pre_InitOff_None_Handler()
    var
        Pg: Page "PAG OMa InitOff";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_InitOff_None_Handler');
    end;

    local procedure Row_Pre_InitOff_F_Trap()
    var
        Pg: Page "PAG OMa InitOff";
        P: TestPage "PAG OMa InitOff";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_InitOff_F_Trap');
    end;

    local procedure Row_Pre_InitOff_F_Handler()
    var
        Pg: Page "PAG OMa InitOff";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_InitOff_F_Handler');
    end;

    local procedure Row_Pre_InitOff_T_Trap()
    var
        Pg: Page "PAG OMa InitOff";
        P: TestPage "PAG OMa InitOff";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_InitOff_T_Trap');
    end;

    local procedure Row_Pre_InitOff_T_Handler()
    var
        Pg: Page "PAG OMa InitOff";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_InitOff_T_Handler');
    end;

    local procedure Row_Pre_InitOn_None_Trap()
    var
        Pg: Page "PAG OMa InitOn";
        P: TestPage "PAG OMa InitOn";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_InitOn_None_Trap');
    end;

    local procedure Row_Pre_InitOn_None_Handler()
    var
        Pg: Page "PAG OMa InitOn";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_InitOn_None_Handler');
    end;

    local procedure Row_Pre_InitOn_F_Trap()
    var
        Pg: Page "PAG OMa InitOn";
        P: TestPage "PAG OMa InitOn";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_InitOn_F_Trap');
    end;

    local procedure Row_Pre_InitOn_F_Handler()
    var
        Pg: Page "PAG OMa InitOn";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_InitOn_F_Handler');
    end;

    local procedure Row_Pre_InitOn_T_Trap()
    var
        Pg: Page "PAG OMa InitOn";
        P: TestPage "PAG OMa InitOn";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_InitOn_T_Trap');
    end;

    local procedure Row_Pre_InitOn_T_Handler()
    var
        Pg: Page "PAG OMa InitOn";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_InitOn_T_Handler');
    end;

    local procedure Row_Pre_OpenOn_None_Trap()
    var
        Pg: Page "PAG OMa OpenOn";
        P: TestPage "PAG OMa OpenOn";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_OpenOn_None_Trap');
    end;

    local procedure Row_Pre_OpenOn_None_Handler()
    var
        Pg: Page "PAG OMa OpenOn";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_OpenOn_None_Handler');
    end;

    local procedure Row_Pre_OpenOn_F_Trap()
    var
        Pg: Page "PAG OMa OpenOn";
        P: TestPage "PAG OMa OpenOn";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_OpenOn_F_Trap');
    end;

    local procedure Row_Pre_OpenOn_F_Handler()
    var
        Pg: Page "PAG OMa OpenOn";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_OpenOn_F_Handler');
    end;

    local procedure Row_Pre_OpenOn_T_Trap()
    var
        Pg: Page "PAG OMa OpenOn";
        P: TestPage "PAG OMa OpenOn";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_OpenOn_T_Trap');
    end;

    local procedure Row_Pre_OpenOn_T_Handler()
    var
        Pg: Page "PAG OMa OpenOn";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_OpenOn_T_Handler');
    end;

    local procedure Row_Pre_OpenOff_None_Trap()
    var
        Pg: Page "PAG OMa OpenOff";
        P: TestPage "PAG OMa OpenOff";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_OpenOff_None_Trap');
    end;

    local procedure Row_Pre_OpenOff_None_Handler()
    var
        Pg: Page "PAG OMa OpenOff";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_OpenOff_None_Handler');
    end;

    local procedure Row_Pre_OpenOff_F_Trap()
    var
        Pg: Page "PAG OMa OpenOff";
        P: TestPage "PAG OMa OpenOff";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_OpenOff_F_Trap');
    end;

    local procedure Row_Pre_OpenOff_F_Handler()
    var
        Pg: Page "PAG OMa OpenOff";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_OpenOff_F_Handler');
    end;

    local procedure Row_Pre_OpenOff_T_Trap()
    var
        Pg: Page "PAG OMa OpenOff";
        P: TestPage "PAG OMa OpenOff";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_OpenOff_T_Trap');
    end;

    local procedure Row_Pre_OpenOff_T_Handler()
    var
        Pg: Page "PAG OMa OpenOff";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_OpenOff_T_Handler');
    end;

    local procedure Row_Pre_AgrOn_None_Trap()
    var
        Pg: Page "PAG OMa AgrOn";
        P: TestPage "PAG OMa AgrOn";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_AgrOn_None_Trap');
    end;

    local procedure Row_Pre_AgrOn_None_Handler()
    var
        Pg: Page "PAG OMa AgrOn";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_AgrOn_None_Handler');
    end;

    local procedure Row_Pre_AgrOn_F_Trap()
    var
        Pg: Page "PAG OMa AgrOn";
        P: TestPage "PAG OMa AgrOn";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_AgrOn_F_Trap');
    end;

    local procedure Row_Pre_AgrOn_F_Handler()
    var
        Pg: Page "PAG OMa AgrOn";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_AgrOn_F_Handler');
    end;

    local procedure Row_Pre_AgrOn_T_Trap()
    var
        Pg: Page "PAG OMa AgrOn";
        P: TestPage "PAG OMa AgrOn";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_AgrOn_T_Trap');
    end;

    local procedure Row_Pre_AgrOn_T_Handler()
    var
        Pg: Page "PAG OMa AgrOn";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_AgrOn_T_Handler');
    end;

    local procedure Row_Pre_FldRO_None_Trap()
    var
        Pg: Page "PAG OMa FldRO";
        P: TestPage "PAG OMa FldRO";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;noteE=No;', Saw, 'Pre_FldRO_None_Trap');
    end;

    local procedure Row_Pre_FldRO_None_Handler()
    var
        Pg: Page "PAG OMa FldRO";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;noteE=No;', Saw, 'Pre_FldRO_None_Handler');
    end;

    local procedure Row_Pre_FldRO_F_Trap()
    var
        Pg: Page "PAG OMa FldRO";
        P: TestPage "PAG OMa FldRO";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_FldRO_F_Trap');
    end;

    local procedure Row_Pre_FldRO_F_Handler()
    var
        Pg: Page "PAG OMa FldRO";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_FldRO_F_Handler');
    end;

    local procedure Row_Pre_FldRO_T_Trap()
    var
        Pg: Page "PAG OMa FldRO";
        P: TestPage "PAG OMa FldRO";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;noteE=No;', Saw, 'Pre_FldRO_T_Trap');
    end;

    local procedure Row_Pre_FldRO_T_Handler()
    var
        Pg: Page "PAG OMa FldRO";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;noteE=No;', Saw, 'Pre_FldRO_T_Handler');
    end;

    local procedure Row_Pre_FldEd_None_Trap()
    var
        Pg: Page "PAG OMa FldEd";
        P: TestPage "PAG OMa FldEd";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_FldEd_None_Trap');
    end;

    local procedure Row_Pre_FldEd_None_Handler()
    var
        Pg: Page "PAG OMa FldEd";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_FldEd_None_Handler');
    end;

    local procedure Row_Pre_FldEd_F_Trap()
    var
        Pg: Page "PAG OMa FldEd";
        P: TestPage "PAG OMa FldEd";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_FldEd_F_Trap');
    end;

    local procedure Row_Pre_FldEd_F_Handler()
    var
        Pg: Page "PAG OMa FldEd";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_FldEd_F_Handler');
    end;

    local procedure Row_Pre_FldEd_T_Trap()
    var
        Pg: Page "PAG OMa FldEd";
        P: TestPage "PAG OMa FldEd";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_FldEd_T_Trap');
    end;

    local procedure Row_Pre_FldEd_T_Handler()
    var
        Pg: Page "PAG OMa FldEd";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_FldEd_T_Handler');
    end;

    local procedure Row_Pre_Part_None_Trap()
    var
        Pg: Page "PAG OMa Part";
        P: TestPage "PAG OMa Part";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Part_None_Trap');
    end;

    local procedure Row_Pre_Part_None_Handler()
    var
        Pg: Page "PAG OMa Part";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Part_None_Handler');
    end;

    local procedure Row_Pre_Part_F_Trap()
    var
        Pg: Page "PAG OMa Part";
        P: TestPage "PAG OMa Part";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_Part_F_Trap');
    end;

    local procedure Row_Pre_Part_F_Handler()
    var
        Pg: Page "PAG OMa Part";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_Part_F_Handler');
    end;

    local procedure Row_Pre_Part_T_Trap()
    var
        Pg: Page "PAG OMa Part";
        P: TestPage "PAG OMa Part";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Part_T_Trap');
    end;

    local procedure Row_Pre_Part_T_Handler()
    var
        Pg: Page "PAG OMa Part";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Part_T_Handler');
    end;

    local procedure Row_Pre_Act_None_Trap()
    var
        Pg: Page "PAG OMa Act";
        P: TestPage "PAG OMa Act";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Act_None_Trap');
    end;

    local procedure Row_Pre_Act_None_Handler()
    var
        Pg: Page "PAG OMa Act";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Act_None_Handler');
    end;

    local procedure Row_Pre_Act_F_Trap()
    var
        Pg: Page "PAG OMa Act";
        P: TestPage "PAG OMa Act";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_Act_F_Trap');
    end;

    local procedure Row_Pre_Act_F_Handler()
    var
        Pg: Page "PAG OMa Act";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_Act_F_Handler');
    end;

    local procedure Row_Pre_Act_T_Trap()
    var
        Pg: Page "PAG OMa Act";
        P: TestPage "PAG OMa Act";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Act_T_Trap');
    end;

    local procedure Row_Pre_Act_T_Handler()
    var
        Pg: Page "PAG OMa Act";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_Act_T_Handler');
    end;

    local procedure Row_Pre_ExtPart_None_Trap()
    var
        Pg: Page "PAG OMa ExtPart";
        P: TestPage "PAG OMa ExtPart";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_ExtPart_None_Trap');
    end;

    local procedure Row_Pre_ExtPart_None_Handler()
    var
        Pg: Page "PAG OMa ExtPart";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_ExtPart_None_Handler');
    end;

    local procedure Row_Pre_ExtPart_F_Trap()
    var
        Pg: Page "PAG OMa ExtPart";
        P: TestPage "PAG OMa ExtPart";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ExtPart_F_Trap');
    end;

    local procedure Row_Pre_ExtPart_F_Handler()
    var
        Pg: Page "PAG OMa ExtPart";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ExtPart_F_Handler');
    end;

    local procedure Row_Pre_ExtPart_T_Trap()
    var
        Pg: Page "PAG OMa ExtPart";
        P: TestPage "PAG OMa ExtPart";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_ExtPart_T_Trap');
    end;

    local procedure Row_Pre_ExtPart_T_Handler()
    var
        Pg: Page "PAG OMa ExtPart";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_ExtPart_T_Handler');
    end;

    local procedure Row_Pre_ExtAct_None_Trap()
    var
        Pg: Page "PAG OMa ExtAct";
        P: TestPage "PAG OMa ExtAct";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_ExtAct_None_Trap');
    end;

    local procedure Row_Pre_ExtAct_None_Handler()
    var
        Pg: Page "PAG OMa ExtAct";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_ExtAct_None_Handler');
    end;

    local procedure Row_Pre_ExtAct_F_Trap()
    var
        Pg: Page "PAG OMa ExtAct";
        P: TestPage "PAG OMa ExtAct";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ExtAct_F_Trap');
    end;

    local procedure Row_Pre_ExtAct_F_Handler()
    var
        Pg: Page "PAG OMa ExtAct";
    begin
        Init();
        Pg.Editable(false); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Pre_ExtAct_F_Handler');
    end;

    local procedure Row_Pre_ExtAct_T_Trap()
    var
        Pg: Page "PAG OMa ExtAct";
        P: TestPage "PAG OMa ExtAct";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_ExtAct_T_Trap');
    end;

    local procedure Row_Pre_ExtAct_T_Handler()
    var
        Pg: Page "PAG OMa ExtAct";
    begin
        Init();
        Pg.Editable(true); Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Pre_ExtAct_T_Handler');
    end;

    local procedure Row_Seq_SecondRunClosed()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); P.Close(); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Seq_SecondRunClosed');
    end;

    local procedure Row_Seq_SecondRunOpen()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Seq_SecondRunOpen');
    end;

    local procedure Row_Seq_SecondRunHandler()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); Pg.Run(); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Seq_SecondRunHandler');
    end;

    local procedure Row_Seq_TrapThenHandler()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); P.Close(); Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Seq_TrapThenHandler');
    end;

    local procedure Row_Seq_HandlerThenTrap()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); Pg.Run(); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Seq_HandlerThenTrap');
    end;

    local procedure Row_Seq_FalseThenTrue()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Seq_FalseThenTrue');
    end;

    local procedure Row_Seq_BetweenRunsTrue()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); P.Close(); Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Seq_BetweenRunsTrue');
    end;

    local procedure Row_Seq_ClearThenRun()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable()); P.Close(); Clear(Pg); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Seq_ClearThenRun');
    end;

    local procedure Row_Seq_VarReads()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('var', Pg.Editable()); P.Close(); S('after', Pg.Editable());
        Assert.AreEqual('var=Yes;after=Yes;', Saw, 'Seq_VarReads');
    end;

    local procedure Row_Seq_ReuseOpenEdit()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe0', P.Editable()); S('nameE0', P.NameF.Editable()); P.Close(); P.OpenEdit(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe0=No;nameE0=No;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Seq_ReuseOpenEdit');
    end;

    local procedure Row_Seq_ReuseOpenView()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe0', P.Editable()); S('nameE0', P.NameF.Editable()); P.Close(); P.OpenView(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe0=No;nameE0=No;pe=No;no=R1;nameE=No;noteE=Yes;', Saw, 'Seq_ReuseOpenView');
    end;

    local procedure Row_Seq_ReuseOpenNew()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe0', P.Editable()); S('nameE0', P.NameF.Editable()); P.Close(); P.OpenNew(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe0=No;nameE0=No;pe=Yes;no=;nameE=Yes;noteE=Yes;', Saw, 'Seq_ReuseOpenNew');
    end;

    local procedure Row_Seq_ReuseOtherVar()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe0', P.Editable()); S('nameE0', P.NameF.Editable()); P.Close(); P.Trap(); Pg2.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe0=No;nameE0=No;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Seq_ReuseOtherVar');
    end;

    local procedure Row_Seq_ReuseStatic()
    var
        Pg: Page "PAG OMa Plain";
        P: TestPage "PAG OMa Plain";
        Pg2: Page "PAG OMa Plain";
    begin
        Init();
        Pg.Editable(false); P.Trap(); Pg.Run(); S('pe0', P.Editable()); S('nameE0', P.NameF.Editable()); P.Close(); P.Trap(); Page.Run(Page::"PAG OMa Plain"); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe0=No;nameE0=No;pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Seq_ReuseStatic');
    end;

    local procedure Row_New_ONInsModCard()
    var
        P: TestPage "PAG OMa ONInsModCard";
    begin
        Init();
        if not TryNew_ONInsModCard(P) then S('err', GetLastErrorText()) else begin S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption()); end;
        Assert.AreEqual('err=Sorry, the current permissions prevented the action. (Page 75032 PAG OMa ONInsModCard Insert: AL Language Coverage Tests);', Saw, 'New_ONInsModCard');
    end;

    local procedure Row_New_ONInsModList()
    var
        P: TestPage "PAG OMa ONInsModList";
    begin
        Init();
        if not TryNew_ONInsModList(P) then S('err', GetLastErrorText()) else begin S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption()); end;
        Assert.AreEqual('err=Sorry, the current permissions prevented the action. (Page 75033 PAG OMa ONInsModList Insert: AL Language Coverage Tests);', Saw, 'New_ONInsModList');
    end;

    local procedure Row_New_ONInsPart()
    var
        P: TestPage "PAG OMa ONInsPart";
    begin
        Init();
        if not TryNew_ONInsPart(P) then S('err', GetLastErrorText()) else begin S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption()); end;
        Assert.AreEqual('err=Sorry, the current permissions prevented the action. (Page 75035 PAG OMa ONInsPart Insert: AL Language Coverage Tests);', Saw, 'New_ONInsPart');
    end;

    local procedure Row_New_ONModPart()
    var
        P: TestPage "PAG OMa ONModPart";
    begin
        Init();
        if not TryNew_ONModPart(P) then S('err', GetLastErrorText()) else begin S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption()); end;
        Assert.AreEqual('pe=Yes;no=;nameE=No;cap=New - PAG OMa ONModPart;', Saw, 'New_ONModPart');
    end;

    local procedure Row_New_ONRoPart()
    var
        P: TestPage "PAG OMa ONRoPart";
    begin
        Init();
        if not TryNew_ONRoPart(P) then S('err', GetLastErrorText()) else begin S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption()); end;
        Assert.AreEqual('pe=No;no=R1;nameE=No;cap=PAG OMa ONRoPart - R1;', Saw, 'New_ONRoPart');
    end;

    local procedure Row_New_ONRoPlus()
    var
        P: TestPage "PAG OMa ONRoPlus";
    begin
        Init();
        if not TryNew_ONRoPlus(P) then S('err', GetLastErrorText()) else begin S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption()); end;
        Assert.AreEqual('pe=No;no=R1;nameE=No;cap=PAG OMa ONRoPlus - R1;', Saw, 'New_ONRoPlus');
    end;

    local procedure Row_New_ONModPlus()
    var
        P: TestPage "PAG OMa ONModPlus";
    begin
        Init();
        if not TryNew_ONModPlus(P) then S('err', GetLastErrorText()) else begin S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption()); end;
        Assert.AreEqual('pe=Yes;no=;nameE=No;cap=New - PAG OMa ONModPlus;', Saw, 'New_ONModPlus');
    end;

    local procedure Row_New_ONRoDlg()
    var
        P: TestPage "PAG OMa ONRoDlg";
    begin
        Init();
        if not TryNew_ONRoDlg(P) then S('err', GetLastErrorText()) else begin S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption()); end;
        Assert.AreEqual('pe=No;no=R1;nameE=No;cap=PAG OMa ONRoDlg - R1;', Saw, 'New_ONRoDlg');
    end;

    local procedure Row_New_ONInsDlg()
    var
        P: TestPage "PAG OMa ONInsDlg";
    begin
        Init();
        if not TryNew_ONInsDlg(P) then S('err', GetLastErrorText()) else begin S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption()); end;
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;cap=PAG OMa ONInsDlg - R1;', Saw, 'New_ONInsDlg');
    end;

    local procedure Row_New_ONModDlg()
    var
        P: TestPage "PAG OMa ONModDlg";
    begin
        Init();
        if not TryNew_ONModDlg(P) then S('err', GetLastErrorText()) else begin S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption()); end;
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;cap=PAG OMa ONModDlg - R1;', Saw, 'New_ONModDlg');
    end;

    local procedure Row_New_ONRoNav()
    var
        P: TestPage "PAG OMa ONRoNav";
    begin
        Init();
        if not TryNew_ONRoNav(P) then S('err', GetLastErrorText()) else begin S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption()); end;
        Assert.AreEqual('pe=No;no=R1;nameE=No;cap=PAG OMa ONRoNav;', Saw, 'New_ONRoNav');
    end;

    local procedure Row_New_ONInsNav()
    var
        P: TestPage "PAG OMa ONInsNav";
    begin
        Init();
        if not TryNew_ONInsNav(P) then S('err', GetLastErrorText()) else begin S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption()); end;
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;cap=PAG OMa ONInsNav;', Saw, 'New_ONInsNav');
    end;

    local procedure Row_New_ONModNav()
    var
        P: TestPage "PAG OMa ONModNav";
    begin
        Init();
        if not TryNew_ONModNav(P) then S('err', GetLastErrorText()) else begin S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('cap', P.Caption()); end;
        Assert.AreEqual('pe=Yes;no=R1;nameE=No;cap=PAG OMa ONModNav;', Saw, 'New_ONModNav');
    end;

    local procedure Row_Cr_CrCaption()
    var
        L: TestPage "PAG OMa Launch";
        P: TestPage "PAG OMa CrCaption";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.ACrCaption.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); asserterror P.New(); S('new', GetLastErrorText()); S('capAfter', P.Caption()); S('noAfter', P."No.".Value());
        Assert.AreEqual('cap=New - Given - R1;pe=Yes;no=R1;nameE=Yes;new=New method failed because Insert is not allowed. Page = New - Given - R1, Id = 75057.;capAfter=New - Given - R1;noAfter=R1;', Saw, 'Cr_CrCaption');
    end;

    local procedure Row_Cr_CrDataFields()
    var
        L: TestPage "PAG OMa Launch";
        P: TestPage "PAG OMa CrDataFields";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.ACrDataFields.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); asserterror P.New(); S('new', GetLastErrorText()); S('capAfter', P.Caption()); S('noAfter', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMa CrDataFields - R1;pe=Yes;no=R1;nameE=Yes;new=New method failed because Insert is not allowed. Page = New - PAG OMa CrDataFields - R1, Id = 75058.;capAfter=New - PAG OMa CrDataFields - R1;noAfter=R1;', Saw, 'Cr_CrDataFields');
    end;

    local procedure Row_Cr_CrDataExpr()
    var
        L: TestPage "PAG OMa Launch";
        P: TestPage "PAG OMa CrDataExpr";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.ACrDataExpr.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); asserterror P.New(); S('new', GetLastErrorText()); S('capAfter', P.Caption()); S('noAfter', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMa CrDataExpr - First;pe=Yes;no=R1;nameE=Yes;new=New method failed because Insert is not allowed. Page = New - PAG OMa CrDataExpr - First, Id = 75059.;capAfter=New - PAG OMa CrDataExpr - First;noAfter=R1;', Saw, 'Cr_CrDataExpr');
    end;

    local procedure Row_Cr_CrRunView()
    var
        L: TestPage "PAG OMa Launch";
        P: TestPage "PAG OMa CrRunView";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.ACrRunView.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); asserterror P.New(); S('new', GetLastErrorText()); S('capAfter', P.Caption()); S('noAfter', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMa CrRunView - R1;pe=Yes;no=R1;nameE=Yes;new=New method failed because Insert is not allowed. Page = New - PAG OMa CrRunView - R1, Id = 75060.;capAfter=New - PAG OMa CrRunView - R1;noAfter=R1;', Saw, 'Cr_CrRunView');
    end;

    local procedure Row_Cr_CrWhere()
    var
        L: TestPage "PAG OMa Launch";
        P: TestPage "PAG OMa CrWhere";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.ACrWhere.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); asserterror P.New(); S('new', GetLastErrorText()); S('capAfter', P.Caption()); S('noAfter', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMa CrWhere - R2;pe=Yes;no=R2;nameE=Yes;new=New method failed because Insert is not allowed. Page = New - PAG OMa CrWhere - R2, Id = 75062.;capAfter=New - PAG OMa CrWhere - R2;noAfter=R2;', Saw, 'Cr_CrWhere');
    end;

    local procedure Row_Cr_CrPart()
    var
        L: TestPage "PAG OMa Launch";
        P: TestPage "PAG OMa CrPart";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.ACrPart.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); asserterror P.New(); S('new', GetLastErrorText()); S('capAfter', P.Caption()); S('noAfter', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMa CrPart - R1;pe=Yes;no=R1;nameE=Yes;new=New method failed because Insert is not allowed. Page = New - PAG OMa CrPart - R1, Id = 75063.;capAfter=New - PAG OMa CrPart - R1;noAfter=R1;', Saw, 'Cr_CrPart');
    end;

    local procedure Row_Cr_CrAct()
    var
        L: TestPage "PAG OMa Launch";
        P: TestPage "PAG OMa CrAct";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.ACrAct.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); asserterror P.New(); S('new', GetLastErrorText()); S('capAfter', P.Caption()); S('noAfter', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMa CrAct - R1;pe=Yes;no=R1;nameE=Yes;new=New method failed because Insert is not allowed. Page = New - PAG OMa CrAct - R1, Id = 75064.;capAfter=New - PAG OMa CrAct - R1;noAfter=R1;', Saw, 'Cr_CrAct');
    end;

    local procedure Row_Cr_CrDelayed()
    var
        L: TestPage "PAG OMa Launch";
        P: TestPage "PAG OMa CrDelayed";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.ACrDelayed.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); asserterror P.New(); S('new', GetLastErrorText()); S('capAfter', P.Caption()); S('noAfter', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMa CrDelayed - R1;pe=Yes;no=R1;nameE=Yes;new=New method failed because Insert is not allowed. Page = New - PAG OMa CrDelayed - R1, Id = 75065.;capAfter=New - PAG OMa CrDelayed - R1;noAfter=R1;', Saw, 'Cr_CrDelayed');
    end;

    local procedure Row_Cr_CrNav()
    var
        L: TestPage "PAG OMa Launch";
    begin
        Init();
        L.OpenEdit(); L.ACrNav.Invoke();
        Assert.AreEqual('cap=PAG OMa CrNav;pe=Yes;no=R1;nameE=Yes;', Saw, 'Cr_CrNav');
    end;

    local procedure Row_Cr_CrSetsCaption()
    var
        L: TestPage "PAG OMa Launch";
        P: TestPage "PAG OMa CrSetsCaption";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.ACrSetsCaption.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); asserterror P.New(); S('new', GetLastErrorText()); S('capAfter', P.Caption()); S('noAfter', P."No.".Value());
        Assert.AreEqual('cap=New - Set - R1;pe=Yes;no=R1;nameE=Yes;new=New method failed because Insert is not allowed. Page = New - Set - R1, Id = 75067.;capAfter=New - Set - R1;noAfter=R1;', Saw, 'Cr_CrSetsCaption');
    end;

    local procedure Row_Cr_CrSetsEditable()
    var
        L: TestPage "PAG OMa Launch";
        P: TestPage "PAG OMa CrSetsEditable";
    begin
        Init();
        L.OpenEdit(); P.Trap(); L.ACrSetsEditable.Invoke(); S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); asserterror P.New(); S('new', GetLastErrorText()); S('capAfter', P.Caption()); S('noAfter', P."No.".Value());
        Assert.AreEqual('cap=New - PAG OMa CrSetsEditable - R1;pe=Yes;no=R1;nameE=No;new=New method failed because Insert is not allowed. Page = New - PAG OMa CrSetsEditable - R1, Id = 75068.;capAfter=New - PAG OMa CrSetsEditable - R1;noAfter=R1;', Saw, 'Cr_CrSetsEditable');
    end;

    local procedure Row_Xt_XTCard_None_Trap()
    var
        Pg: Page "PAG OMa XTCard";
        P: TestPage "PAG OMa XTCard";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTCard_None_Trap');
    end;

    local procedure Row_Xt_XTCard_T_Trap()
    var
        Pg: Page "PAG OMa XTCard";
        P: TestPage "PAG OMa XTCard";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTCard_T_Trap');
    end;

    local procedure Row_Xt_XTCard_OpenEdit()
    var
        P: TestPage "PAG OMa XTCard";
    begin
        Init();
        P.OpenEdit(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTCard_OpenEdit');
    end;

    local procedure Row_Xt_XTCard_OpenView()
    var
        P: TestPage "PAG OMa XTCard";
    begin
        Init();
        P.OpenView(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTCard_OpenView');
    end;

    local procedure Row_Xt_XTCard_OpenNew()
    var
        P: TestPage "PAG OMa XTCard";
    begin
        Init();
        P.OpenNew(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTCard_OpenNew');
    end;

    local procedure Row_Xt_XTCard_Handler()
    var
        Pg: Page "PAG OMa XTCard";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTCard_Handler');
    end;

    local procedure Row_Xt_XTList_None_Trap()
    var
        Pg: Page "PAG OMa XTList";
        P: TestPage "PAG OMa XTList";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTList_None_Trap');
    end;

    local procedure Row_Xt_XTList_T_Trap()
    var
        Pg: Page "PAG OMa XTList";
        P: TestPage "PAG OMa XTList";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTList_T_Trap');
    end;

    local procedure Row_Xt_XTList_OpenEdit()
    var
        P: TestPage "PAG OMa XTList";
    begin
        Init();
        P.OpenEdit(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTList_OpenEdit');
    end;

    local procedure Row_Xt_XTList_OpenView()
    var
        P: TestPage "PAG OMa XTList";
    begin
        Init();
        P.OpenView(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTList_OpenView');
    end;

    local procedure Row_Xt_XTList_OpenNew()
    var
        P: TestPage "PAG OMa XTList";
    begin
        Init();
        P.OpenNew(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTList_OpenNew');
    end;

    local procedure Row_Xt_XTList_Handler()
    var
        Pg: Page "PAG OMa XTList";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTList_Handler');
    end;

    local procedure Row_Xt_XTWksh_None_Trap()
    var
        Pg: Page "PAG OMa XTWksh";
        P: TestPage "PAG OMa XTWksh";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTWksh_None_Trap');
    end;

    local procedure Row_Xt_XTWksh_T_Trap()
    var
        Pg: Page "PAG OMa XTWksh";
        P: TestPage "PAG OMa XTWksh";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTWksh_T_Trap');
    end;

    local procedure Row_Xt_XTWksh_OpenEdit()
    var
        P: TestPage "PAG OMa XTWksh";
    begin
        Init();
        P.OpenEdit(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTWksh_OpenEdit');
    end;

    local procedure Row_Xt_XTWksh_OpenView()
    var
        P: TestPage "PAG OMa XTWksh";
    begin
        Init();
        P.OpenView(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTWksh_OpenView');
    end;

    local procedure Row_Xt_XTWksh_Handler()
    var
        Pg: Page "PAG OMa XTWksh";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=No;', Saw, 'Xt_XTWksh_Handler');
    end;

    local procedure Row_Xt_XFCard_None_Trap()
    var
        Pg: Page "PAG OMa XFCard";
        P: TestPage "PAG OMa XFCard";
    begin
        Init();
        P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Xt_XFCard_None_Trap');
    end;

    local procedure Row_Xt_XFCard_T_Trap()
    var
        Pg: Page "PAG OMa XFCard";
        P: TestPage "PAG OMa XFCard";
    begin
        Init();
        Pg.Editable(true); P.Trap(); Pg.Run(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Xt_XFCard_T_Trap');
    end;

    local procedure Row_Xt_XFCard_OpenEdit()
    var
        P: TestPage "PAG OMa XFCard";
    begin
        Init();
        P.OpenEdit(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Xt_XFCard_OpenEdit');
    end;

    local procedure Row_Xt_XFCard_OpenView()
    var
        P: TestPage "PAG OMa XFCard";
    begin
        Init();
        P.OpenView(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=No;no=R1;nameE=No;noteE=Yes;', Saw, 'Xt_XFCard_OpenView');
    end;

    local procedure Row_Xt_XFCard_OpenNew()
    var
        P: TestPage "PAG OMa XFCard";
    begin
        Init();
        P.OpenNew(); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
        Assert.AreEqual('pe=Yes;no=;nameE=Yes;noteE=Yes;', Saw, 'Xt_XFCard_OpenNew');
    end;

    local procedure Row_Xt_XFCard_Handler()
    var
        Pg: Page "PAG OMa XFCard";
    begin
        Init();
        Pg.Run();
        Assert.AreEqual('pe=Yes;no=R1;nameE=Yes;noteE=Yes;', Saw, 'Xt_XFCard_Handler');
    end;

    local procedure Init()
    var
        Row: Record "PAG OMa Row";
    begin
        Saw := '';
        Row.DeleteAll();
        Row."No." := 'R1';
        Row.Name := 'First';
        Row.Insert();
        Row."No." := 'R2';
        Row.Name := 'Second';
        Row.Insert();
        Commit();
    end;

    local procedure S(What: Text; Value: Variant)
    begin
        Saw += What + '=' + Format(Value) + ';';
    end;

    [TryFunction]

    local procedure TryNew_ONInsModCard(var P: TestPage "PAG OMa ONInsModCard")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryNew_ONInsModList(var P: TestPage "PAG OMa ONInsModList")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryNew_ONInsPart(var P: TestPage "PAG OMa ONInsPart")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryNew_ONModPart(var P: TestPage "PAG OMa ONModPart")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryNew_ONRoPart(var P: TestPage "PAG OMa ONRoPart")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryNew_ONRoPlus(var P: TestPage "PAG OMa ONRoPlus")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryNew_ONInsPlus(var P: TestPage "PAG OMa ONInsPlus")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryNew_ONModPlus(var P: TestPage "PAG OMa ONModPlus")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryNew_ONRoDlg(var P: TestPage "PAG OMa ONRoDlg")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryNew_ONInsDlg(var P: TestPage "PAG OMa ONInsDlg")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryNew_ONModDlg(var P: TestPage "PAG OMa ONModDlg")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryNew_ONRoNav(var P: TestPage "PAG OMa ONRoNav")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryNew_ONInsNav(var P: TestPage "PAG OMa ONInsNav")
    begin
        P.OpenNew();
    end;

    [TryFunction]

    local procedure TryNew_ONModNav(var P: TestPage "PAG OMa ONModNav")
    begin
        P.OpenNew();
    end;

    [PageHandler]
    procedure H_Plain(var P: TestPage "PAG OMa Plain")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_ROProp(var P: TestPage "PAG OMa ROProp")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_EdTrue(var P: TestPage "PAG OMa EdTrue")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_InsOff(var P: TestPage "PAG OMa InsOff")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_ModOff(var P: TestPage "PAG OMa ModOff")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_DelOff(var P: TestPage "PAG OMa DelOff")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_List(var P: TestPage "PAG OMa List")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_Doc(var P: TestPage "PAG OMa Doc")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_PlusList(var P: TestPage "PAG OMa ListPlus")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_Wksh(var P: TestPage "PAG OMa Wksh")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [ModalPageHandler]
    procedure HM_Dlg(var P: TestPage "PAG OMa Dlg")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [ModalPageHandler]
    procedure HM_Nav(var P: TestPage "PAG OMa Nav")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_NoSrc(var P: TestPage "PAG OMa NoSrc")
    begin
        S('pe', P.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_Temp(var P: TestPage "PAG OMa Temp")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_View(var P: TestPage "PAG OMa View")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_InitOff(var P: TestPage "PAG OMa InitOff")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_InitOn(var P: TestPage "PAG OMa InitOn")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_OpenOn(var P: TestPage "PAG OMa OpenOn")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_OpenOff(var P: TestPage "PAG OMa OpenOff")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_AgrOn(var P: TestPage "PAG OMa AgrOn")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_FldRO(var P: TestPage "PAG OMa FldRO")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_FldEd(var P: TestPage "PAG OMa FldEd")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_Part(var P: TestPage "PAG OMa Part")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_Act(var P: TestPage "PAG OMa Act")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_ExtPart(var P: TestPage "PAG OMa ExtPart")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_ExtAct(var P: TestPage "PAG OMa ExtAct")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_ExtRO(var P: TestPage "PAG OMa ExtRO")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [ModalPageHandler]
    procedure HC_CrNav(var P: TestPage "PAG OMa CrNav")
    begin
        S('cap', P.Caption()); S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable());
    end;

    [PageHandler]
    procedure H_XTCard(var P: TestPage "PAG OMa XTCard")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_XTList(var P: TestPage "PAG OMa XTList")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_XTWksh(var P: TestPage "PAG OMa XTWksh")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_XFCard(var P: TestPage "PAG OMa XFCard")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_WsIns(var P: TestPage "PAG OMa WsIns")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;

    [PageHandler]
    procedure H_WsPlain(var P: TestPage "PAG OMa WsPlain")
    begin
        S('pe', P.Editable()); S('no', P."No.".Value()); S('nameE', P.NameF.Editable()); S('noteE', P.NoteF.Editable());
    end;
}
