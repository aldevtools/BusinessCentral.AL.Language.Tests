// BC Documentation: https://learn.microsoft.com/dynamics365/business-central/dev-itpro/developer/devenv-testing-pages
// Scope: in-scope (Cloud-compatible)
// BC versions: 27.5+
// local object: a page extension action calculates the host field and a worker commits the change through a separate record.

codeunit 69917 "PAG Doc Action Worker"
{
    procedure ChangeDocument(var Host: Record "PAG Doc Action Header"; ShowModal: Boolean)
    var
        Writer: Record "PAG Doc Action Header";
        Detail: Record "PAG Doc Action Detail";
        Workspace: Page "PAG Doc Action Modal";
    begin
        Detail.Get(Host.Id);
        Detail."Related Code" := 'LINKED';
        Detail.Modify();
        Host.CalcFields("Related Code");
        Host.TestField("Related Code", 'LINKED');
        Commit();

        if ShowModal then begin
            Detail.SetRange(Id, Host.Id);
            Workspace.SetTableView(Detail);
            Workspace.RunModal();
        end;

        Writer.Get(Host.Id);
        Writer.Description := 'Stored by action';
        Writer.Modify(true);
        Commit();
    end;

    procedure StoreHeader(var Host: Record "PAG Doc Action Header"; ShowModal: Boolean)
    var
        Writer: Record "PAG Doc Action Header";
        Detail: Record "PAG Doc Action Detail";
        Workspace: Page "PAG Doc Action Modal";
    begin
        Commit();
        if ShowModal then begin
            Detail.SetRange(Id, Host.Id);
            Workspace.SetTableView(Detail);
            Workspace.RunModal();
        end;
        Writer.Get(Host.Id);
        Writer.Description := 'Stored by action';
        Writer.Modify(true);
        Commit();
    end;

}

pageextension 69918 "PAG Doc Action Host Ext" extends "PAG Doc Action Host"
{
    actions
    {
        addlast(Processing)
        {
            action(WriteWithModal)
            {
                Caption = 'Write with modal';
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Rec.Description := Rec.Description;
                    Worker.ChangeDocument(Rec, true);
                end;
            }
            action(WriteAfterRestoringField)
            {
                Caption = 'Write after restoring a field';
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                    PreviousDescription: Text[50];
                begin
                    PreviousDescription := Rec.Description;
                    Rec.Description := 'Temporary action value';
                    Rec.Description := PreviousDescription;
                    Worker.ChangeDocument(Rec, false);
                end;
            }
            action(WriteWithoutModal)
            {
                Caption = 'Write without modal';
                ApplicationArea = All;
                trigger OnAction()
                var
                    Worker: Codeunit "PAG Doc Action Worker";
                begin
                    Worker.ChangeDocument(Rec, false);
                end;
            }
        }
    }
}
