
document.addEventListener("DOMContentLoaded", function () {

    const menuToggle = document.getElementById("menuToggle");
    const overlay = document.querySelector(".sidebar-overlay");

    if (!menuToggle) {
        return;
    }

    function openMenu() {
        document.body.classList.add("sidebar-open");
        menuToggle.setAttribute("aria-expanded", "true");
    }

    function closeMenu() {
        document.body.classList.remove("sidebar-open");
        menuToggle.setAttribute("aria-expanded", "false");
    }

    menuToggle.addEventListener("click", function () {

        if (document.body.classList.contains("sidebar-open")) {
            closeMenu();
        } else {
            openMenu();
        }

    });

    if (overlay) {
        overlay.addEventListener("click", closeMenu);
    }

    document.querySelectorAll(".sidebar a").forEach(function (link) {
        link.addEventListener("click", closeMenu);
    });

    document.addEventListener("keydown", function (event) {
        if (event.key === "Escape") {
            closeMenu();
        }
    });

});
