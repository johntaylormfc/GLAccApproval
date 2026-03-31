pageextension 50100 "G/L Account Card Approval Ext" extends "G/L Account Card"
{
    layout
    {
        addlast(General)
        {
            group("Approval")
            {
                field("GL Acc. Approval Status"; Rec."GL Acc. Approval Status")
                {
                    ApplicationArea = Basic, Suite;
                    Importance = Promoted;
                    StyleExpr = ApprovalStatusStyle();
                    Editable = false;
                    ToolTip = 'Shows the approval status of this G/L Account.';
                }
            }
        }

        modify("No.")
        {
            Editable = NOT IsLocked();
        }

        modify(Name)
        {
            Editable = NOT IsLocked();
        }

        modify("Search Name")
        {
            Editable = NOT IsLocked();
        }

        modify("Account Type")
        {
            Editable = NOT IsLocked();
        }

        modify("Income/Balance")
        {
            Editable = NOT IsLocked();
        }

        modify("Direct Posting")
        {
            Editable = NOT IsLocked();
        }

        modify(Blocked)
        {
            Editable = NOT IsLocked();
        }

        modify("Debit/Credit")
        {
            Editable = NOT IsLocked();
        }

        modify("Gen. Posting Type")
        {
            Editable = NOT IsLocked();
        }

        modify("Account Category")
        {
            Editable = NOT IsLocked();
        }

        modify("Account Subcategory")
        {
            Editable = NOT IsLocked();
        }
    }

    actions
    {
        addafter("&Account")
        {
            group("Approval")
            {
                Caption = 'Approval';

                action("Send Approval Request")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Send Approval Request';
                    Enabled = CanSendForApproval();
                    Image = SendApprovalRequest;
                    ToolTip = 'Submit this G/L Account for approval.';

                    trigger OnAction()
                    var
                        GLAccApprovalMgt: Codeunit "G/L Account Approval Mgt.";
                        ApprovalMgmt: Codeunit "Approval Mgt.";
                        RecRef: RecordRef;
                        ErrorMessage: Text;
                    begin
                        RecRef.GetTable(Rec);

                        if not GLAccApprovalMgt.CanSendForApproval(Rec, ErrorMessage) then begin
                            Message('%1', ErrorMessage);
                            exit;
                        end;

                        if ApprovalMgmt.CheckApprovalPossible(RecRef) then
                            if ApprovalMgmt.TrySendApprovalRequest(RecRef) then begin
                                Rec."GL Acc. Approval Status" := Rec."GL Acc. Approval Status"::"Pending Approval";
                                Rec."Approval Record ID" := Rec.RecordId;
                                Rec.Modify(true);
                                CurrPage.Update(true);
                                Message('Approval request has been sent.');
                            end;
                    end;
                }

                action("Cancel Approval Request")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'Cancel Approval Request';
                    Enabled = CanCancelApproval();
                    Image = CancelApprovalRequest;
                    ToolTip = 'Cancel the pending approval request for this G/L Account.';

                    trigger OnAction()
                    var
                        ApprovalMgmt: Codeunit "Approval Mgt.";
                        ApprovalEntry: Record "Approval Entry";
                        GLAccApprovalMgt: Codeunit "G/L Account Approval Mgt.";
                        RecRef: RecordRef;
                    begin
                        RecRef.GetTable(Rec);

                        ApprovalEntry.SetRange("Record ID", Rec.RecordId);
                        ApprovalEntry.SetFilter(Status, '%1', ApprovalEntry.Status::Pending);
                        if ApprovalEntry.FindFirst() then begin
                            if ApprovalMgmt.CancelApprovalRequest(RecRef) then begin
                                GLAccApprovalMgt.OnCancelGLAccApproval(Rec);
                                CurrPage.Update(true);
                                Message('Approval request has been cancelled.');
                            end;
                        end;
                    end;
                }

                action("View Approval Entries")
                {
                    ApplicationArea = Basic, Suite;
                    Caption = 'View Approval Entries';
                    Image = ViewDetails;
                    ToolTip = 'View the approval history for this G/L Account.';
                    RunObject = Page "Approval Entries";
                    RunPageLink = "Record ID" = field("Approval Record ID");
                    RunPageView = sorting("Sequence No.") order(descending);
                }
            }
        }

        addafter("Statics")
        {
            action("Show Last Approved Fields")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Show Last Approved Fields';
                Image = ShowDetails;
                ToolTip = 'Shows the last approved field values for comparison.';
                Enabled = Rec."GL Acc. Approval Status" = Rec."GL Acc. Approval Status"::Approved;

                trigger OnAction()
                var
                    GLAccApprovalMgt: Codeunit "G/L Account Approval Mgt.";
                begin
                    // Shows last approved values in a message for comparison
                    Message(
                        'Last Approved Values:\' +
                        'Name: %1\' +
                        'Search Name: %2\' +
                        'Account Type: %3\' +
                        'Income/Balance: %4\' +
                        'Direct Posting: %5\' +
                        'Blocked: %6\' +
                        'Debit/Credit: %7\' +
                        'Gen. Posting Type: %8\' +
                        'Account Category: %9\' +
                        'Account Subcategory: %10',
                        Rec."Last Approved Name",
                        Rec."Last Approved Search Name",
                        Format(Rec."Last Approved Account Type"),
                        Format(Rec."Last Approved Income/Balance"),
                        Format(Rec."Last Approved Direct Posting"),
                        Format(Rec."Last Approved Blocked"),
                        Format(Rec."Last Approved Debit/Credit"),
                        Format(Rec."Last Approved Gen. Posting Type"),
                        Rec."Last Approved Account Category",
                        Rec."Last Approved Account Subcategory"
                    );
                end;
            }
        }
    }

    trigger OnAfterGetRecord()
    begin
        UpdateActionEnablement();
    end;

    trigger OnOpenPage()
    begin
        UpdateActionEnablement();
    end;

    local procedure IsLocked(): Boolean
    begin
        exit(Rec."GL Acc. Approval Status" = Rec."GL Acc. Approval Status"::"Pending Approval");
    end;

    local procedure CanSendForApproval(): Boolean
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if Rec."GL Acc. Approval Status" <> Rec."GL Acc. Approval Status"::Open then
            exit(false);

        ApprovalEntry.SetRange("Record ID", Rec.RecordId);
        ApprovalEntry.SetFilter(Status, '<>%1', ApprovalEntry.Status::Canceled);
        exit(ApprovalEntry.IsEmpty());
    end;

    local procedure CanCancelApproval(): Boolean
    var
        ApprovalEntry: Record "Approval Entry";
    begin
        if Rec."GL Acc. Approval Status" <> Rec."GL Acc. Approval Status"::"Pending Approval" then
            exit(false);

        ApprovalEntry.SetRange("Record ID", Rec.RecordId);
        ApprovalEntry.SetFilter(Status, '%1', ApprovalEntry.Status::Pending);
        exit(not ApprovalEntry.IsEmpty());
    end;

    local procedure ApprovalStatusStyle(): Text
    begin
        case Rec."GL Acc. Approval Status" of
            Rec."GL Acc. Approval Status"::Open:
                exit('Standard');
            Rec."GL Acc. Approval Status"::"Pending Approval":
                exit('Ambiguous');
            Rec."GL Acc. Approval Status"::Approved:
                exit('Favorable');
            Rec."GL Acc. Approval Status"::Rejected:
                exit('Unfavorable');
        end;
    end;

    local procedure UpdateActionEnablement()
    begin
        CurrPage."Send Approval Request".Enabled(CanSendForApproval());
        CurrPage."Cancel Approval Request".Enabled(CanCancelApproval());
    end;
}
