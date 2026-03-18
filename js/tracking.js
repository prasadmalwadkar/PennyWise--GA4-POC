(function () {
  'use strict';

  function showToast(message) {
    var container = document.getElementById('toast-container');
    var toast = document.createElement('div');
    toast.className = 'toast';
    toast.textContent = message;
    container.appendChild(toast);
    setTimeout(function () { toast.remove(); }, 3000);
  }

  document.addEventListener('DOMContentLoaded', function () {

    // -- Login -----------------------------------------------------------
    var btnLogin = document.getElementById('btn-login');
    var loginStatus = document.getElementById('login-status');

    btnLogin.addEventListener('click', function () {
      gtag('set', { user_id: 'PW-98765' });
      gtag('set', 'user_properties', { account_tier: 'free' });
      gtag('event', 'login', { method: 'simulated' });

      btnLogin.disabled = true;
      btnLogin.textContent = 'Signed In';
      loginStatus.innerHTML = '<span class="signed-in-label">Signed in as PW-98765</span>';
      showToast('Login event sent — user PW-98765');
    });

    // -- Log Expense -----------------------------------------------------
    var expenseForm = document.getElementById('expense-form');

    expenseForm.addEventListener('submit', function (e) {
      e.preventDefault();

      var category = document.getElementById('expense-category').value;
      var amount   = parseInt(document.getElementById('expense-amount').value, 10);

      if (!amount || amount <= 0) {
        showToast('Please enter a valid amount');
        return;
      }

      gtag('event', 'log_expense', {
        expense_category: category,
        expense_amount: amount,
        currency: 'USD'
      });

      showToast('Expense logged — $' + amount + ' ' + category);
      expenseForm.reset();
    });

    // -- Premium Purchase ------------------------------------------------
    var btnPurchase = document.getElementById('btn-purchase');

    btnPurchase.addEventListener('click', function () {
      gtag('event', 'purchase', {
        transaction_id: 'TXN-' + Date.now(),
        value: 9.99,
        currency: 'USD',
        items: [{
          item_id: 'PW-PREMIUM',
          item_name: 'PennyWise Premium',
          price: 9.99,
          quantity: 1
        }]
      });

      btnPurchase.disabled = true;
      btnPurchase.textContent = 'Purchased!';
      showToast('Purchase event sent — $9.99 PennyWise Premium');
    });
  });
})();
