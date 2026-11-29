namespace PowerAutomateApprovals.Integration;

using Microsoft.Purchases.Document;

pageextension 54100 "PAA Purchase Order" extends "Purchase Order"
{
    actions
    {
        addlast(Navigation)
        {
            action(PAAApprovalRequests)
            {
                ApplicationArea = All;
                Caption = 'Payment Approval Requests';
                ToolTip = 'View the payment approval requests and decisions for this purchase order.';
                Image = Approvals;
                RunObject = page "PAA Approval Requests";
                RunPageLink = "Order No." = field("No.");
            }
        }
    }
}