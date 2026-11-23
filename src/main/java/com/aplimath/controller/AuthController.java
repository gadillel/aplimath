package com.aplimath.controller;

import com.aplimath.model.User;
import com.aplimath.repository.UserRepository;
import com.aplimath.service.PhotoStorage;
import jakarta.servlet.http.HttpSession;
import jakarta.validation.Valid;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.validation.BindingResult;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.time.LocalDate;

@Controller
public class AuthController {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final PhotoStorage photoStorage;

    public AuthController(UserRepository userRepository, PasswordEncoder passwordEncoder, PhotoStorage photoStorage) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.photoStorage = photoStorage;
    }

    @GetMapping("/login")
    public String loginPage() {
        return "login";
    }

    @GetMapping("/register")
    public String registerPage(Model model) {
        model.addAttribute("mascottes", photoStorage.mascottes());
        return "register";
    }

    @PostMapping("/login")
    public String login(@RequestParam String login,
                        @RequestParam String pass,
                        HttpSession session,
                        RedirectAttributes redirectAttributes) {
        return userRepository.findByLogin(login)
                .filter(user -> passwordEncoder.matches(pass, user.getPass()))
                .map(user -> {
                    session.setAttribute("userLogin", user.getLogin());
                    session.setAttribute("userPrenom", user.getPrenom());
                    session.setAttribute("userLogo", user.getLogo());
                    return "redirect:/";
                })
                .orElseGet(() -> {
                    redirectAttributes.addFlashAttribute("error", "Login ou mot de passe incorrect");
                    return "redirect:/login";
                });
    }

    @GetMapping("/logout")
    public String logout(HttpSession session) {
        session.invalidate();
        return "redirect:/login";
    }

    @PostMapping("/register")
    public String register(@Valid User user,
                           BindingResult bindingResult,
                           @RequestParam(value = "logo", required = false) String logo,
                           @RequestParam(value = "fichier", required = false) MultipartFile fichier,
                           Model model,
                           RedirectAttributes redirectAttributes) {
        if (bindingResult.hasErrors() || user.getLogin() == null || user.getLogin().isBlank()) {
            model.addAttribute("error", "Tous les champs sont obligatoires");
            model.addAttribute("user", user);
            model.addAttribute("mascottes", photoStorage.mascottes());
            return "register";
        }
        if (userRepository.findByLogin(user.getLogin()).isPresent()) {
            model.addAttribute("error", "Ce login existe déjà");
            model.addAttribute("user", user);
            model.addAttribute("mascottes", photoStorage.mascottes());
            return "register";
        }
        String logoPath = null;
        if (fichier != null && !fichier.isEmpty()) {
            logoPath = photoStorage.savePhoto(fichier, user.getLogin());
            if (logoPath == null) {
                model.addAttribute("error", "Image invalide (format JPG ou PNG attendu)");
                model.addAttribute("user", user);
                model.addAttribute("mascottes", photoStorage.mascottes());
                return "register";
            }
        } else if (logo != null && !logo.isBlank()) {
            logoPath = logo.startsWith("/") ? logo : "/image/mascote/" + logo;
        }
        user.setLogo(logoPath);
        user.setPass(passwordEncoder.encode(user.getPass()));
        userRepository.save(user);
        redirectAttributes.addFlashAttribute("success", "Compte créé, vous pouvez vous connecter");
        return "redirect:/login";
    }
}
