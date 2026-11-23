package com.aplimath.controller;

import com.aplimath.model.User;
import com.aplimath.repository.UserRepository;
import com.aplimath.service.PhotoStorage;
import jakarta.servlet.http.HttpSession;
import org.springframework.security.crypto.password.PasswordEncoder;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.RequestParam;
import org.springframework.web.multipart.MultipartFile;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;

import java.time.LocalDate;

@Controller
public class UserController {

    private final UserRepository userRepository;
    private final PasswordEncoder passwordEncoder;
    private final PhotoStorage photoStorage;

    public UserController(UserRepository userRepository, PasswordEncoder passwordEncoder, PhotoStorage photoStorage) {
        this.userRepository = userRepository;
        this.passwordEncoder = passwordEncoder;
        this.photoStorage = photoStorage;
    }

    @GetMapping("/user/edit")
    public String editPage(HttpSession session, Model model) {
        String login = (String) session.getAttribute("userLogin");
        User user = userRepository.findByLogin(login).orElseThrow();
        model.addAttribute("user", user);
        model.addAttribute("userLogin", login);
        model.addAttribute("userPrenom", session.getAttribute("userPrenom"));
        model.addAttribute("userLogo", session.getAttribute("userLogo"));
        model.addAttribute("mascottes", photoStorage.mascottes());
        return "edit";
    }

    @PostMapping("/user/edit")
    public String edit(@RequestParam String login,
                       @RequestParam(required = false) String pass,
                       @RequestParam String nom,
                       @RequestParam String prenom,
                       @RequestParam(required = false) String dateNaissance,
                       @RequestParam(value = "logo", required = false) String logo,
                       @RequestParam(value = "fichier", required = false) MultipartFile fichier,
                       HttpSession session,
                       RedirectAttributes redirectAttributes) {
        String oldLogin = (String) session.getAttribute("userLogin");
        User user = userRepository.findByLogin(oldLogin).orElseThrow();

        if (pass != null && !pass.isBlank()) {
            user.setPass(passwordEncoder.encode(pass));
        }
        user.setNom(nom);
        user.setPrenom(prenom);
        if (dateNaissance != null && !dateNaissance.isBlank()) {
            user.setDateNaissance(LocalDate.parse(dateNaissance));
        }

        if (fichier != null && !fichier.isEmpty()) {
            String logoPath = photoStorage.savePhoto(fichier, login);
            if (logoPath == null) {
                redirectAttributes.addFlashAttribute("error", "Image invalide (format JPG ou PNG attendu)");
                return "redirect:/user/edit";
            }
            user.setLogo(logoPath);
        } else if (logo != null && !logo.isBlank()) {
            user.setLogo(logo.startsWith("/") ? logo : "/image/mascote/" + logo);
        }

        if (!login.equals(oldLogin)) {
            if (userRepository.findByLogin(login).isPresent()) {
                redirectAttributes.addFlashAttribute("error", "Ce login existe déjà");
                return "redirect:/user/edit";
            }
            user.setLogin(login);
        }

        userRepository.save(user);
        session.setAttribute("userLogin", user.getLogin());
        session.setAttribute("userPrenom", user.getPrenom());
        session.setAttribute("userLogo", user.getLogo());
        redirectAttributes.addFlashAttribute("success", "Profil mis à jour");
        return "redirect:/";
    }
}
