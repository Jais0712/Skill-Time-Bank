// Shared JavaScript Utility Functions for Skill Time Bank

document.addEventListener("DOMContentLoaded", () => {
  initModals();
  initSearchFilter();
  initFormValidation();
});

/**
 * Handle popup modals (e.g., Booking request form)
 */
function initModals() {
  const triggers = document.querySelectorAll("[data-open-modal]");
  const closeBtns = document.querySelectorAll(".close-btn");

  triggers.forEach((trigger) => {
    trigger.addEventListener("click", (e) => {
      e.preventDefault();
      const modalId = trigger.getAttribute("data-open-modal");
      const modal = document.getElementById(modalId);
      if (modal) {
        modal.classList.add("active");

        // If opening booking modal, dynamically prefill teacher name or skill title
        const skillTitle = trigger.getAttribute("data-skill-title");
        const teacherName = trigger.getAttribute("data-teacher-name");
        const skillRate = trigger.getAttribute("data-skill-rate");

        if (skillTitle) {
          const titleEl = modal.querySelector(".modal-skill-title");
          if (titleEl) titleEl.innerText = skillTitle;
        }
        if (teacherName) {
          const teacherEl = modal.querySelector(".modal-teacher-name");
          if (teacherEl) teacherEl.innerText = teacherName;
        }
        if (skillRate) {
          const rateEl = modal.querySelector(".modal-rate-value");
          if (rateEl) {
            rateEl.innerText = skillRate;
            // Trigger calculation
            calculateTotalCredits(modal, skillRate);
          }
        }
      }
    });
  });

  closeBtns.forEach((btn) => {
    btn.addEventListener("click", () => {
      const modal = btn.closest(".modal-overlay");
      if (modal) modal.classList.remove("active");
    });
  });

  // Close on clicking overlay background
  window.addEventListener("click", (e) => {
    if (e.target.classList.contains("modal-overlay")) {
      e.target.classList.remove("active");
    }
  });
}

/**
 * Calculate expected credit cost in booking form
 */
function calculateTotalCredits(modal, rate) {
  const durationInput = modal.querySelector("#durationInput");
  const totalEl = modal.querySelector("#totalCostDisplay");

  if (durationInput && totalEl && rate) {
    const updateCost = () => {
      const hours = parseFloat(durationInput.value) || 0;
      const cost = Math.ceil(hours * parseFloat(rate));
      totalEl.innerText = `${cost} Credits`;

      // Check against mock balance (e.g. 5)
      const balanceEl = document.querySelector(".credits-count");
      if (balanceEl) {
        const currentBalance = parseFloat(balanceEl.innerText) || 5;
        if (cost > currentBalance) {
          totalEl.style.color = "#ef4444"; // Danger Red
        } else {
          totalEl.style.color = "#10b981"; // Success Green
        }
      }
    };

    durationInput.removeEventListener("input", updateCost);
    durationInput.addEventListener("input", updateCost);
    updateCost(); // execution run once on load
  }
}

/**
 * Basic client-side marketplace search filtering logic
 */
function initSearchFilter() {
  const searchInput = document.getElementById("searchField");
  const selectFilter = document.getElementById("categoryFilter");
  const cards = document.querySelectorAll(".card-item");

  if (searchInput || selectFilter) {
    const performSearch = () => {
      const query = searchInput ? searchInput.value.toLowerCase().trim() : "";
      const categorySelect = selectFilter
        ? selectFilter.value.toLowerCase()
        : "";

      cards.forEach((card) => {
        const title = card.querySelector("h3").innerText.toLowerCase();
        const userName = card
          .querySelector(".user-details h3")
          .innerText.toLowerCase();
        const badges = Array.from(card.querySelectorAll(".badge-offered")).map(
          (b) => b.innerText.toLowerCase(),
        );

        // Matches either userName, title, or individual badge names
        const matchesSearch =
          title.includes(query) ||
          userName.includes(query) ||
          badges.some((b) => b.includes(query));

        // Filter by category dropdown (mock connection - reading badge tags or data-category attr)
        const cardCategory = card.getAttribute("data-category") || "";
        const matchesCategory =
          categorySelect === "" ||
          cardCategory.toLowerCase() === categorySelect;

        if (matchesSearch && matchesCategory) {
          card.style.display = "flex";
        } else {
          card.style.display = "none";
        }
      });

      // Update total active match counter
      updateActiveCardCount();
    };

    if (searchInput) searchInput.addEventListener("input", performSearch);
    if (selectFilter) selectFilter.addEventListener("change", performSearch);
  }
}

function updateActiveCardCount() {
  const countLabel = document.querySelector(".showing-count");
  if (countLabel) {
    const visibleCards = document.querySelectorAll(
      ".card-item[style='display: flex;'], .card-item:not([style*='display: none'])",
    ).length;
    const totalCards = document.querySelectorAll(".card-item").length;
    countLabel.innerText = `Showing ${visibleCards} of ${totalCards} users`;
  }
}

/**
 * Handle form validates and safety warnings
 */
function initFormValidation() {
  const forms = document.querySelectorAll("form");
  forms.forEach((form) => {
    form.addEventListener("submit", (e) => {
      const passwordInput = form.querySelector("input[type='password']");
      if (passwordInput && passwordInput.value.length < 6) {
        alert("Security Warning: Password must be at least 6 characters long.");
        e.preventDefault();
        return;
      }

      // Check for negative numbers in currency / time fields
      const numberFields = form.querySelectorAll("input[type='number']");
      let negativeDetected = false;
      numberFields.forEach((field) => {
        if (parseFloat(field.value) <= 0) {
          alert("Error: Values must be greater than zero.");
          negativeDetected = true;
        }
      });
      if (negativeDetected) {
        e.preventDefault();
      }
    });
  });
}
