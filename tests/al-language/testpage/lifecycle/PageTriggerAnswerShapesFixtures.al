// Fixtures for PageTriggerAnswerShapes.al and PageDialogOpenNew.al: one page per page shape, and one page extension on
// each. Every page trigger logs its name ('I', 'M'; the extension 'XI', 'XM'), the table triggers log 'Ti' and 'Tm', and
// OnClosePage of a page with its own window logs 'Cl'.

table 89814 "PTV Row"
{
    fields
    {
        field(1; Id; Integer) { }
        field(2; Name; Text[30]) { }
        field(3; Other; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        S: Codeunit "PTV State";
    begin
        S.Log('Ti');
    end;

    trigger OnModify()
    var
        S: Codeunit "PTV State";
    begin
        S.Log('Tm');
    end;
}

table 95546 "PTV Code Row"
{
    fields
    {
        field(1; Id; Code[20]) { }
        field(2; Name; Text[30]) { }
        field(3; Other; Text[30]) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        S: Codeunit "PTV State";
    begin
        S.Log('Ti');
    end;

    trigger OnModify()
    var
        S: Codeunit "PTV State";
    begin
        S.Log('Tm');
    end;
}

table 95547 "PTV Line"
{
    fields
    {
        field(1; Doc; Integer) { }
        field(2; Id; Integer) { }
        field(3; Name; Text[30]) { }
        field(4; Other; Text[30]) { }
    }
    keys
    {
        key(PK; Doc, Id) { Clustered = true; }
    }

    trigger OnInsert()
    var
        S: Codeunit "PTV State";
    begin
        S.Log('Ti');
    end;

    trigger OnModify()
    var
        S: Codeunit "PTV State";
    begin
        S.Log('Tm');
    end;
}

table 95548 "PTV Head"
{
    fields
    {
        field(1; Id; Integer) { }
    }
    keys
    {
        key(PK; Id) { Clustered = true; }
    }
}

// The log of what ran, and who answers No: the page or the extension, in OnInsertRecord ('I') or OnModifyRecord ('M').
codeunit 89814 "PTV State"
{
    SingleInstance = true;

    var
        T: Text;
        Answer: Text;
        TriggerName: Text;

    procedure Init(NewTriggerName: Text; NewAnswer: Text)
    begin
        TriggerName := NewTriggerName;
        Answer := NewAnswer;
        T := '';
    end;

    procedure Log(What: Text)
    begin
        T += What + ' ';
    end;

    procedure Trace(): Text
    begin
        exit(T.TrimEnd());
    end;

    procedure PageSaysNo(Which: Text): Boolean
    begin
        exit((Which = TriggerName) and (Answer = 'page No'));
    end;

    procedure ExtensionAnswer(Which: Text): Boolean
    begin
        exit((Which <> TriggerName) or (Answer <> 'extension No'));
    end;
}

page 89814 "PTV Document"
{
    PageType = Document;
    SourceTable = "PTV Row";

    layout
    {
        area(content)
        {
            group(G)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
                field(Other; Rec.Other) { }
            }
        }
    }
    actions
    {
        area(processing)
        {
            action(Act)
            {
                trigger OnAction()
                begin
                    S.Log('A');
                end;
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(not S.PageSaysNo('I'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(not S.PageSaysNo('M'));
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTV State";
}

page 95546 "PTV Document Delayed"
{
    PageType = Document;
    SourceTable = "PTV Row";
    DelayedInsert = true;

    layout
    {
        area(content)
        {
            group(G)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
                field(Other; Rec.Other) { }
            }
        }
    }
    actions
    {
        area(processing)
        {
            action(Act)
            {
                trigger OnAction()
                begin
                    S.Log('A');
                end;
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(not S.PageSaysNo('I'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(not S.PageSaysNo('M'));
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTV State";
}

page 95547 "PTV Worksheet"
{
    PageType = Worksheet;
    SourceTable = "PTV Row";

    layout
    {
        area(content)
        {
            repeater(G)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
                field(Other; Rec.Other) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(not S.PageSaysNo('I'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(not S.PageSaysNo('M'));
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTV State";
}

page 95548 "PTV Worksheet Delayed"
{
    PageType = Worksheet;
    SourceTable = "PTV Row";
    DelayedInsert = true;

    layout
    {
        area(content)
        {
            repeater(G)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
                field(Other; Rec.Other) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(not S.PageSaysNo('I'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(not S.PageSaysNo('M'));
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTV State";
}

page 95549 "PTV List Plus"
{
    PageType = ListPlus;
    SourceTable = "PTV Row";

    layout
    {
        area(content)
        {
            repeater(G)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
                field(Other; Rec.Other) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(not S.PageSaysNo('I'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(not S.PageSaysNo('M'));
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTV State";
}

page 95550 "PTV List Plus Delayed"
{
    PageType = ListPlus;
    SourceTable = "PTV Row";
    DelayedInsert = true;

    layout
    {
        area(content)
        {
            repeater(G)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
                field(Other; Rec.Other) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(not S.PageSaysNo('I'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(not S.PageSaysNo('M'));
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTV State";
}

page 89815 "PTV Dialog"
{
    PageType = StandardDialog;
    SourceTable = "PTV Row";

    layout
    {
        area(content)
        {
            group(G)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
                field(Other; Rec.Other) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(not S.PageSaysNo('I'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(not S.PageSaysNo('M'));
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTV State";
}

page 89816 "PTV Dialog Delayed"
{
    PageType = StandardDialog;
    SourceTable = "PTV Row";
    DelayedInsert = true;

    layout
    {
        area(content)
        {
            group(G)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
                field(Other; Rec.Other) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(not S.PageSaysNo('I'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(not S.PageSaysNo('M'));
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTV State";
}

page 89817 "PTV Split Lines"
{
    PageType = ListPart;
    SourceTable = "PTV Line";
    AutoSplitKey = true;

    layout
    {
        area(content)
        {
            repeater(G)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
                field(Other; Rec.Other) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(not S.PageSaysNo('I'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(not S.PageSaysNo('M'));
    end;

    var
        S: Codeunit "PTV State";
}

page 89818 "PTV Split Lines Delayed"
{
    PageType = ListPart;
    SourceTable = "PTV Line";
    AutoSplitKey = true;
    DelayedInsert = true;

    layout
    {
        area(content)
        {
            repeater(G)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
                field(Other; Rec.Other) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(not S.PageSaysNo('I'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(not S.PageSaysNo('M'));
    end;

    var
        S: Codeunit "PTV State";
}

page 89819 "PTV Split Host"
{
    PageType = Document;
    SourceTable = "PTV Head";

    layout
    {
        area(content)
        {
            group(G)
            {
                field(Id; Rec.Id) { }
            }
            part(Lines; "PTV Split Lines")
            {
                SubPageLink = Doc = field(Id);
            }
        }
    }

    trigger OnClosePage()
    var
        S: Codeunit "PTV State";
    begin
        S.Log('Cl');
    end;
}

page 89820 "PTV Split Host Delayed"
{
    PageType = Document;
    SourceTable = "PTV Head";

    layout
    {
        area(content)
        {
            group(G)
            {
                field(Id; Rec.Id) { }
            }
            part(Lines; "PTV Split Lines Delayed")
            {
                SubPageLink = Doc = field(Id);
            }
        }
    }

    trigger OnClosePage()
    var
        S: Codeunit "PTV State";
    begin
        S.Log('Cl');
    end;
}

page 89821 "PTV Plain Part"
{
    PageType = ListPart;
    SourceTable = "PTV Row";

    layout
    {
        area(content)
        {
            repeater(G)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
                field(Other; Rec.Other) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(not S.PageSaysNo('I'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(not S.PageSaysNo('M'));
    end;

    var
        S: Codeunit "PTV State";
}

page 89822 "PTV Plain Host"
{
    PageType = Document;
    SourceTable = "PTV Head";

    layout
    {
        area(content)
        {
            group(G)
            {
                field(Id; Rec.Id) { }
            }
            part(Lines; "PTV Plain Part") { }
        }
    }

    trigger OnClosePage()
    var
        S: Codeunit "PTV State";
    begin
        S.Log('Cl');
    end;
}

page 89823 "PTV Code Document"
{
    PageType = Document;
    SourceTable = "PTV Code Row";

    layout
    {
        area(content)
        {
            group(G)
            {
                field(Id; Rec.Id) { }
                field(Name; Rec.Name) { }
                field(Other; Rec.Other) { }
            }
        }
    }

    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    begin
        S.Log('I');
        exit(not S.PageSaysNo('I'));
    end;

    trigger OnModifyRecord(): Boolean
    begin
        S.Log('M');
        exit(not S.PageSaysNo('M'));
    end;

    trigger OnClosePage()
    begin
        S.Log('Cl');
    end;

    var
        S: Codeunit "PTV State";
}

pageextension 95545 "PTV Document Ext" extends "PTV Document"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XI');
        exit(S.ExtensionAnswer('I'));
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XM');
        exit(S.ExtensionAnswer('M'));
    end;
}

pageextension 95546 "PTV Document Delayed Ext" extends "PTV Document Delayed"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XI');
        exit(S.ExtensionAnswer('I'));
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XM');
        exit(S.ExtensionAnswer('M'));
    end;
}

pageextension 95547 "PTV Worksheet Ext" extends "PTV Worksheet"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XI');
        exit(S.ExtensionAnswer('I'));
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XM');
        exit(S.ExtensionAnswer('M'));
    end;
}

pageextension 95548 "PTV Worksheet Delayed Ext" extends "PTV Worksheet Delayed"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XI');
        exit(S.ExtensionAnswer('I'));
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XM');
        exit(S.ExtensionAnswer('M'));
    end;
}

pageextension 95549 "PTV List Plus Ext" extends "PTV List Plus"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XI');
        exit(S.ExtensionAnswer('I'));
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XM');
        exit(S.ExtensionAnswer('M'));
    end;
}

pageextension 95550 "PTV List Plus Delayed Ext" extends "PTV List Plus Delayed"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XI');
        exit(S.ExtensionAnswer('I'));
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XM');
        exit(S.ExtensionAnswer('M'));
    end;
}

pageextension 95551 "PTV Dialog Ext" extends "PTV Dialog"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XI');
        exit(S.ExtensionAnswer('I'));
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XM');
        exit(S.ExtensionAnswer('M'));
    end;
}

pageextension 95552 "PTV Dialog Delayed Ext" extends "PTV Dialog Delayed"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XI');
        exit(S.ExtensionAnswer('I'));
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XM');
        exit(S.ExtensionAnswer('M'));
    end;
}

pageextension 95553 "PTV Split Lines Ext" extends "PTV Split Lines"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XI');
        exit(S.ExtensionAnswer('I'));
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XM');
        exit(S.ExtensionAnswer('M'));
    end;
}

pageextension 95554 "PTV Split Lines Delayed Ext" extends "PTV Split Lines Delayed"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XI');
        exit(S.ExtensionAnswer('I'));
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XM');
        exit(S.ExtensionAnswer('M'));
    end;
}

pageextension 95555 "PTV Plain Part Ext" extends "PTV Plain Part"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XI');
        exit(S.ExtensionAnswer('I'));
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XM');
        exit(S.ExtensionAnswer('M'));
    end;
}

pageextension 95556 "PTV Code Document Ext" extends "PTV Code Document"
{
    trigger OnInsertRecord(BelowxRec: Boolean): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XI');
        exit(S.ExtensionAnswer('I'));
    end;

    trigger OnModifyRecord(): Boolean
    var
        S: Codeunit "PTV State";
    begin
        S.Log('XM');
        exit(S.ExtensionAnswer('M'));
    end;
}
