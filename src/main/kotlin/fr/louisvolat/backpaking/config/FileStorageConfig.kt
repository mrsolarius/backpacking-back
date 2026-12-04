package fr.louisvolat.backpaking.config

import org.springframework.beans.factory.annotation.Value
import org.springframework.context.annotation.Configuration
import org.springframework.http.CacheControl
import org.springframework.web.servlet.config.annotation.ResourceHandlerRegistry
import org.springframework.web.servlet.config.annotation.WebMvcConfigurer
import java.nio.file.Path
import java.nio.file.Paths
import java.time.Duration

@Configuration
class FileStorageConfig : WebMvcConfigurer {

    @Value("\${app.upload.dir}")
    private lateinit var uploadDir: String

    override fun addResourceHandlers(registry: ResourceHandlerRegistry) {
        val uploadPath: Path = Paths.get(uploadDir)
        val uploadAbsolutePath = uploadPath.toFile().absolutePath

        registry.addResourceHandler("/uploads/**")
            .addResourceLocations("file:$uploadAbsolutePath/")
            // Photos immuables (chemin par UUID). Spring Security n'ajoute pas son no-store
            // quand Cache-Control est déjà défini.
            .setCacheControl(CacheControl.maxAge(Duration.ofDays(365)).cachePublic())
    }
}