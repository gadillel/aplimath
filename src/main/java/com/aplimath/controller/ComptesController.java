package com.aplimath.controller;

import com.aplimath.model.User;
import com.aplimath.repository.UserRepository;
import jakarta.servlet.http.HttpSession;
import org.springframework.data.domain.Sort;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

/** Gestion des comptes par l'admin : changer le mot de passe d'un utilisateur (mot de passe oublié). */
@Controller
public class ComptesController {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;

    public ComptesController(UserRepository userRepository, PasswordEncoder passwordEncoder) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
    }

    private static boolean estAdmin(HttpSession session) {
        return "admin".equals(session.getAttribute("userLogin"));
    }

    @GetMapping("/comptes")
    public String comptes(Model model, HttpSession session) {
        if (!estAdmin(session)) {
            return "redirect:/";
        }
        model.addAttribute("userLogin", session.getAttribute("userLogin"));
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        model.addAttribute("comptes", userRepository.findAll(Sort.by("login")));
        return "comptes";
    }

    @PostMapping("/comptes/{id}/pass")
    public String changerPass(@PathVariable Long id, @RequestParam String pass,
                              HttpSession session, RedirectAttributes redirectAttributes) {
        if (!estAdmin(session)) {
            return "redirect:/";
        }
        User user = userRepository.findById(id).orElse(null);
        if (user == null) {
            redirectAttributes.addFlashAttribute("error", "Compte introuvable");
        } else if (pass == null || pass.isBlank()) {
            redirectAttributes.addFlashAttribute("error", "Le mot de passe ne peut pas être vide");
        } else {
            user.setPass(passwordEncoder.encode(pass));
            userRepository.save(user);
            redirectAttributes.addFlashAttribute("success",
                    "Mot de passe de « " + user.getLogin() + " » changé");
        }
        return "redirect:/comptes";
    }
}
