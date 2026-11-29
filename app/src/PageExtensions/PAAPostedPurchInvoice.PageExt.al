namespace PowerAutomateApprovals.Integration;

using Microsoft.Purchases.History;

pageextension 54101 "PAA Posted Purch. Invoice" extends "Posted Purchase Invoice"
{
    actions
    {
        addlast(Navigation)
        {
            action(PAAApprovalRequests)
            {
                ApplicationArea = All;
                Caption = 'Payment Approval Requests';
                ToolTip = 'View the payment approval requests and decisions for the purchase order this invoice was posted from. Use this to see why the invoice is on payment hold.';
                Image = Approvals;
                Enabled = HasOrderNo;
                RunObject = page "PAA Approval Requests";
                RunPageLink = "Order No." = field("Order No.");
            }
        }
    }

    trigger OnAfterGetCurrRecord()
    begin
        HasOrderNo := Rec."Order No." <> '';
    end;

    var
        HasOrderNo: Boolean;
}