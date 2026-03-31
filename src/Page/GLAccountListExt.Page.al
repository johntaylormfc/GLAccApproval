pageextension 50101 "G/L Account List Approval Ext" extends "G/L Account List"
{
    layout
    {
        addlast(Columns)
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

    actions
    {
        addfirst("Approval")
        {
            separator()
            {
            }

            action("Send Approval Request")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Send Approval Request';
                Enabled = CanSendForApproval();
                Image = SendApprovalRequest;
                ToolTip = 'Submit the selected G/L Account(s) for approval.';

                trigger OnAction()
                var
                    GLAccApprovalMgt: Codeunit "G/L Account Approval Mgt.";
                    ApprovalMgmt: Codeunit "Approval Mgt.";
                    RecRef: RecordRef;
                    GLAcc: Record "G/L Account";
                    ErrorMessage: Text;
                    ApprovalSent: Integer;
                    ApprovalFailed: Integer;
                    AlreadyPending: Integer;
                begin
                    RecRef.GetTable(Rec);
                    GLAcc.Copy(Rec);

                    if Rec.FindSet() then
                        repeat
                            GLAcc."GL Acc. Approval Status" := GLAcc."GL Acc. Approval Status"::Open;
                            RecRef.GetTable(GLAcc);

                            if not GLAccApprovalMgt.CanSendForApproval(GLAcc, ErrorMessage) then begin
                                ApprovalFailed += 1;
                                continue;
                            end;

                            if ApprovalMgmt.CheckApprovalPossible(RecRef) then
                                if ApprovalMgmt.TrySendApprovalRequest(RecRef) then begin
                                    GLAcc."GL Acc. Approval Status" := GLAcc."GL Acc. Approval Status"::"Pending Approval";
                                    GLAcc."Approval Record ID" := GLAcc.RecordId;
                                    GLAcc.Modify(true);
                                    ApprovalSent += 1;
                                end
                                else
                                    ApprovalFailed += 1
                            else
                                ApprovalFailed += 1;
                        until Rec.Next() = 0;

                    if ApprovalSent > 0 then
                        Message('Approval request(s) sent: %1', ApprovalSent);
                    if ApprovalFailed > 0 then
                        Message('Approval request(s) failed: %1', ApprovalFailed);

                    CurrPage.Update(false);
                end;
            }

            action("Cancel Approval Request")
            {
                ApplicationArea = Basic, Suite;
                Caption = 'Cancel Approval Request';
                Enabled = CanCancelApproval();
                Image = CancelApprovalRequest;
                ToolTip = 'Cancel the pending approval request for the selected G/L Account(s).';

                trigger OnAction()
                var
                    ApprovalMgmt: Codeunit "Approval Mgt.";
                    ApprovalEntry: Record "Approval Entry";
                    GLAccApprovalMgt: Codeunit "G/L Account Approval Mgt.";
                    RecRef: RecordRef;
                    GLAcc: Record "G/L Account";
                    Canceled: Integer;
                begin
                    Rec.GetTable(Rec);
                    GLAcc.Copy(Rec);

                    if Rec.FindSet() then
                        repeat
                            RecRef.GetTable(GLAcc);

                            ApprovalEntry.SetRange("Record ID", GLAcc.RecordId);
                            ApprovalEntry.SetFilter(Status, '%1', ApprovalEntry.Status::Pending);
                            if ApprovalEntry.FindFirst() then begin
                                if ApprovalMgmt.CancelApprovalRequest(RecRef) then begin
                                    GLAccApprovalMgt.OnCancelGLAccApproval(GLAcc);
                                    Canceled += 1;
                                end;
                            end;
                        until Rec.Next() = 0;

                    if Canceled > 0 then
                        Message('Approval request(s) cancelled: %1', Canceled);

                    CurrPage.Update(false);
                end;
            }
        }
    }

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
}
